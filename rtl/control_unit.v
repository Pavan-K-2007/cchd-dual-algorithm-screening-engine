// =============================================================================
// Module: control_unit (Module F — Top-Level Session & Capture Coordinator)
// Description:
//   Coordinates measurement capture, mode latching, independent algorithm
//   execution, retest interval timer handshaking, and error/reset handling.
//   Prevents unintended transitions by gating sample_valid strictly to the
//   CTRL_WAIT_SAMPLE state.
//
// Standard: Synthesizable Verilog-2001
// =============================================================================
`timescale 1ns / 1ps

module control_unit (
    input  wire       clk,
    input  wire       reset,           // Synchronous active-high reset
    input  wire       start,           // Initiates a new screening session
    input  wire       sample_valid,    // Indicates valid external SpO2 input
    input  wire [1:0] mode_in,         // 00/11=Dual, 01=Alg1 Only, 10=Alg2 Only

    // Feedback from Input Interface
    input  wire       input_error,
    input  wire       sample_captured,

    // Feedback from Retest Timer
    input  wire       timer_done,

    // Feedback from Independent Algorithm Engines
    input  wire       alg1_need_retest,
    input  wire       alg1_done,
    input  wire       alg2_need_retest,
    input  wire       alg2_done,

    // Control Outputs to Datapath, Timer & Algorithm Engines
    output reg  [1:0] mode_reg,        // Latched operating mode for active session
    output reg        session_start,   // 1-cycle strobe starting enabled engines
    output wire       alg1_en_start,   // Enable for Alg 1 on session_start
    output wire       alg2_en_start,   // Enable for Alg 2 on session_start
    output reg        capture_en,      // Strobe to input_interface
    output reg        clear_error,     // Clears input_interface error on new session
    output reg        eval_strobe,     // Strobe to active engines after capture
    output reg        sys_error,       // Propagates input fault to active engines
    output reg        timer_start,     // Starts retest wait timer
    output reg        timer_abort,     // Aborts timer on new session/error
    output wire       retest_ready,    // Advances waiting engines to RETEST_CAPTURE

    // External System Status Outputs
    output wire [2:0] sys_stage,
    output reg        ready_for_sample,
    output reg        waiting_retest,
    output reg        session_done,
    output reg        error_flag
);

    // 3-Bit Control FSM State Encoding (Exact 8 states: 3'd0..3'd7)
    localparam [2:0] CTRL_IDLE         = 3'd0;
    localparam [2:0] CTRL_WAIT_SAMPLE  = 3'd1;
    localparam [2:0] CTRL_CAPTURE_WAIT = 3'd2;
    localparam [2:0] CTRL_EVAL         = 3'd3;
    localparam [2:0] CTRL_CHECK        = 3'd4;
    localparam [2:0] CTRL_WAIT_TIMER   = 3'd5;
    localparam [2:0] CTRL_DONE         = 3'd6;
    localparam [2:0] CTRL_ERROR        = 3'd7;

    reg [2:0] state;
    reg [2:0] next_state;

    assign sys_stage = state;

    // Normalize reserved mode 2'b11 safely to Dual Mode (2'b00)
    wire [1:0] norm_mode_in;
    assign norm_mode_in  = (mode_in == 2'b11) ? 2'b00 : mode_in;
    assign alg1_en_start = (norm_mode_in != 2'b10);
    assign alg2_en_start = (norm_mode_in != 2'b01);

    // Active engine enables from latched mode_reg
    wire alg1_en;
    wire alg2_en;
    wire any_need_retest;
    wire all_done;

    assign alg1_en         = (mode_reg != 2'b10);
    assign alg2_en         = (mode_reg != 2'b01);
    assign any_need_retest = (alg1_en & alg1_need_retest) | (alg2_en & alg2_need_retest);
    assign all_done        = (~alg1_en | alg1_done) & (~alg2_en | alg2_done);

    assign retest_ready    = (state == CTRL_WAIT_TIMER) & timer_done;

    // -------------------------------------------------------------------------
    // Combinational Next-State & Control Output Logic (Zero Latch Inference)
    // -------------------------------------------------------------------------
    always @(*) begin
        next_state       = state;
        session_start    = 1'b0;
        capture_en       = 1'b0;
        clear_error      = 1'b0;
        eval_strobe      = 1'b0;
        sys_error        = 1'b0;
        timer_start      = 1'b0;
        timer_abort      = 1'b0;
        ready_for_sample = 1'b0;
        waiting_retest   = 1'b0;
        session_done     = 1'b0;
        error_flag       = 1'b0;

        case (state)
            CTRL_IDLE: begin
                if (start) begin
                    session_start = 1'b1;
                    clear_error   = 1'b1;
                    timer_abort   = 1'b1;
                    next_state    = CTRL_WAIT_SAMPLE;
                end
            end

            CTRL_WAIT_SAMPLE: begin
                ready_for_sample = 1'b1;
                if (sample_valid) begin
                    capture_en = 1'b1;
                    next_state = CTRL_CAPTURE_WAIT;
                end
            end

            CTRL_CAPTURE_WAIT: begin
                if (input_error) begin
                    sys_error   = 1'b1;
                    timer_abort = 1'b1;
                    next_state  = CTRL_ERROR;
                end else if (sample_captured) begin
                    eval_strobe = 1'b1;
                    next_state  = CTRL_EVAL;
                end else begin
                    next_state = CTRL_WAIT_SAMPLE;
                end
            end

            CTRL_EVAL: begin
                // Active algorithm engine(s) complete evaluation on this clock edge
                next_state = CTRL_CHECK;
            end

            CTRL_CHECK: begin
                if (any_need_retest) begin
                    timer_start = 1'b1;
                    next_state  = CTRL_WAIT_TIMER;
                end else if (all_done) begin
                    next_state = CTRL_DONE;
                end else begin
                    next_state = CTRL_WAIT_SAMPLE;
                end
            end

            CTRL_WAIT_TIMER: begin
                waiting_retest = 1'b1;
                if (timer_done) begin
                    next_state = CTRL_WAIT_SAMPLE;
                end
            end

            CTRL_DONE: begin
                session_done = 1'b1;
                if (start) begin
                    session_start = 1'b1;
                    clear_error   = 1'b1;
                    timer_abort   = 1'b1;
                    next_state    = CTRL_WAIT_SAMPLE;
                end
            end

            CTRL_ERROR: begin
                error_flag = 1'b1;
                sys_error  = 1'b1;
                if (start) begin
                    session_start = 1'b1;
                    clear_error   = 1'b1;
                    timer_abort   = 1'b1;
                    next_state    = CTRL_WAIT_SAMPLE;
                end
            end

            default: begin
                next_state = CTRL_IDLE;
            end
        endcase
    end

    // -------------------------------------------------------------------------
    // Sequential State & Mode Latch Registers
    // -------------------------------------------------------------------------
    always @(posedge clk) begin
        if (reset) begin
            state    <= CTRL_IDLE;
            mode_reg <= 2'b00;
        end else begin
            state <= next_state;
            if (session_start) begin
                mode_reg <= norm_mode_in;
            end
        end
    end

endmodule
