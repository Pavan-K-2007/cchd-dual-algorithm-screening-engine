// =============================================================================
// Module: algorithm_2011 (Module D — Original 2011 AAP Screening Engine)
// Reference:
//   Kemper AR et al., Pediatrics 2011; 128(5): e1259-e1267.
//
// Verified Clinical Decision Rules (Translated to Independent Digital Logic):
//   - Immediate FAIL : (RH < 90%) OR (FOOT < 90%)
//   - PASS           : NOT(Immediate FAIL) AND ((RH >= 95%) OR (FOOT >= 95%))
//                      AND (DIFF <= 3%)
//   - RETEST         : NOT(Immediate FAIL) AND NOT(PASS)
//   - Max Retests    : 2 retests (up to 3 total measurements)
//   - Final FAIL     : Immediate FAIL on any screen, OR indeterminate on
//                      Retest 2 (when retest_cnt == MAX_RETESTS).
//
// Hardware Architecture (ADDC):
//   - Completely independent combinational decision gates (OR gate for >=95%).
//   - Independent 9-state Moore FSM (4-bit binary state register).
//   - Independent 2-bit retest counter (0..2) and 2-bit measurement counter (0..3).
//   - Glitch-free Moore outputs derived solely from current state.
//
// Standard: Synthesizable Verilog-2001
// =============================================================================
`timescale 1ns / 1ps

module algorithm_2011 #(
    parameter [1:0] MAX_RETESTS = 2'd2
)(
    input  wire       clk,
    input  wire       reset,           // Synchronous active-high reset
    input  wire       session_start,   // Starts/restarts a screening session
    input  wire       engine_en_start, // High if Alg 1 is enabled for new session
    input  wire       eval_strobe,     // 1-cycle pulse when valid sample is ready
    input  wire       retest_ready,    // 1-cycle pulse when retest timer expires
    input  wire       sys_error,       // High when invalid input (>100) is detected

    // Threshold comparator flags (from Module C)
    input  wire       rh_lt_90,
    input  wire       foot_lt_90,
    input  wire       rh_ge_95,
    input  wire       foot_ge_95,
    input  wire       diff_le_3,
    input  wire       diff_gt_3,

    // Independent Engine Outputs
    output reg  [1:0] result,          // 00=NONE, 01=PASS, 10=RETEST, 11=FAIL
    output wire [3:0] state_out,       // Current 4-bit FSM state
    output reg  [1:0] retest_cnt,      // Completed retest count (0..2)
    output reg  [1:0] meas_cnt,        // Total measurements evaluated (0..3)
    output reg        need_retest,     // High in RETEST_REQUIRED state
    output reg        done,            // High in terminal states (PASS/FAIL/ERROR)
    output reg        error_out        // High in ERROR state
);

    // -------------------------------------------------------------------------
    // 4-Bit Binary Moore FSM State Encoding
    // -------------------------------------------------------------------------
    localparam [3:0] IDLE               = 4'd0;
    localparam [3:0] INPUT_CAPTURE      = 4'd1;
    localparam [3:0] INITIAL_EVALUATION = 4'd2;
    localparam [3:0] RETEST_REQUIRED    = 4'd3;
    localparam [3:0] RETEST_CAPTURE     = 4'd4;
    localparam [3:0] RETEST_EVALUATION  = 4'd5;
    localparam [3:0] SCREEN_PASS        = 4'd6;
    localparam [3:0] SCREEN_FAIL        = 4'd7;
    localparam [3:0] ERROR              = 4'd8;

    // 2-Bit Standardized Result Encoding
    localparam [1:0] RES_NONE   = 2'b00;
    localparam [1:0] RES_PASS   = 2'b01;
    localparam [1:0] RES_RETEST = 2'b10;
    localparam [1:0] RES_FAIL   = 2'b11;

    reg [3:0] state;
    reg [3:0] next_state;

    assign state_out = state;

    // -------------------------------------------------------------------------
    // Independent Combinational Decision Logic (2011 AAP Rules)
    // Key hardware signature: (rh_ge_95 | foot_ge_95) uses an OR gate.
    // -------------------------------------------------------------------------
    wire imm_fail_2011;
    wire pass_2011;
    wire retest_2011;

    assign imm_fail_2011 = rh_lt_90 | foot_lt_90;
    assign pass_2011     = (~imm_fail_2011) & (rh_ge_95 | foot_ge_95) & diff_le_3;
    assign retest_2011   = (~imm_fail_2011) & (~pass_2011) & (diff_gt_3 | (~rh_ge_95 & ~foot_ge_95));

    // -------------------------------------------------------------------------
    // Combinational Next-State Logic (Zero Latch Inference)
    // -------------------------------------------------------------------------
    always @(*) begin
        next_state = state;

        if (session_start) begin
            next_state = engine_en_start ? INPUT_CAPTURE : IDLE;
        end else begin
            case (state)
                IDLE: begin
                    next_state = IDLE;
                end

                INPUT_CAPTURE: begin
                    if (sys_error) begin
                        next_state = ERROR;
                    end else if (eval_strobe) begin
                        next_state = INITIAL_EVALUATION;
                    end
                end

                INITIAL_EVALUATION: begin
                    if (imm_fail_2011) begin
                        next_state = SCREEN_FAIL;
                    end else if (pass_2011) begin
                        next_state = SCREEN_PASS;
                    end else if (retest_2011) begin
                        next_state = RETEST_REQUIRED;
                    end else begin
                        next_state = ERROR;
                    end
                end

                RETEST_REQUIRED: begin
                    if (sys_error) begin
                        next_state = ERROR;
                    end else if (retest_ready) begin
                        next_state = RETEST_CAPTURE;
                    end
                end

                RETEST_CAPTURE: begin
                    if (sys_error) begin
                        next_state = ERROR;
                    end else if (eval_strobe) begin
                        next_state = RETEST_EVALUATION;
                    end
                end

                RETEST_EVALUATION: begin
                    if (imm_fail_2011) begin
                        next_state = SCREEN_FAIL;
                    end else if (pass_2011) begin
                        next_state = SCREEN_PASS;
                    end else if (retest_2011) begin
                        // 2011 AAP allows up to MAX_RETESTS (2) retests
                        if (retest_cnt < MAX_RETESTS) begin
                            next_state = RETEST_REQUIRED;
                        end else begin
                            next_state = SCREEN_FAIL;
                        end
                    end else begin
                        next_state = ERROR;
                    end
                end

                // Terminal states lock their outcome until a new session_start or reset
                SCREEN_PASS: begin
                    next_state = SCREEN_PASS;
                end

                SCREEN_FAIL: begin
                    next_state = SCREEN_FAIL;
                end

                ERROR: begin
                    next_state = ERROR;
                end

                default: begin
                    next_state = IDLE;
                end
            endcase
        end
    end

    // -------------------------------------------------------------------------
    // Sequential State Register & Independent Retest / Measurement Counters
    // -------------------------------------------------------------------------
    always @(posedge clk) begin
        if (reset) begin
            state      <= IDLE;
            retest_cnt <= 2'd0;
            meas_cnt   <= 2'd0;
        end else begin
            state <= next_state;

            if (session_start) begin
                retest_cnt <= 2'd0;
                meas_cnt   <= 2'd0;
            end else begin
                if ((state == INPUT_CAPTURE) && eval_strobe && !sys_error) begin
                    meas_cnt <= 2'd1;
                end else if ((state == RETEST_CAPTURE) && eval_strobe && !sys_error) begin
                    retest_cnt <= retest_cnt + 2'd1;
                    meas_cnt   <= meas_cnt + 2'd1;
                end
            end
        end
    end

    // -------------------------------------------------------------------------
    // Moore Output Decoder (Depends Strictly on Current Registered State)
    // -------------------------------------------------------------------------
    always @(*) begin
        result      = RES_NONE;
        need_retest = 1'b0;
        done        = 1'b0;
        error_out   = 1'b0;

        case (state)
            IDLE,
            INPUT_CAPTURE,
            INITIAL_EVALUATION: begin
                result = RES_NONE;
            end

            RETEST_REQUIRED: begin
                result      = RES_RETEST;
                need_retest = 1'b1;
            end

            RETEST_CAPTURE,
            RETEST_EVALUATION: begin
                result = RES_RETEST;
            end

            SCREEN_PASS: begin
                result = RES_PASS;
                done   = 1'b1;
            end

            SCREEN_FAIL: begin
                result = RES_FAIL;
                done   = 1'b1;
            end

            ERROR: begin
                result    = RES_NONE;
                done      = 1'b1;
                error_out = 1'b1;
            end

            default: begin
                result = RES_NONE;
            end
        endcase
    end

endmodule
