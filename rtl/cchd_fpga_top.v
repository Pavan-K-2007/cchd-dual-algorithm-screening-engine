// =============================================================================
// Module: cchd_fpga_top (EDGE Artix-7 XC7A35T-1FTG256 Hardware Wrapper)
// Board:  AllAboutFPGA EDGE Artix-7 Development Board (50 MHz Clock @ N11)
//
// Physical I/O Mapping:
//   - SW[6:0]   : FOOT_SPO2[6:0] (7-bit unsigned binary, 0..100)
//   - SW[13:7]  : RH_SPO2[6:0]   (7-bit unsigned binary, 0..100)
//   - SW[15:14] : MODE[1:0]      (00=Dual, 01=Alg1 Only, 10=Alg2 Only)
//   - BTN_START (M14) : Start / restart screening session (debounced)
//   - BTN_SAMPLE(K13) : Capture SpO2 sample (debounced)
//   - BTN_RESET (L14) : Synchronous active-high reset (debounced)
//   - BTN_DISP  (L13) : Hold to display live decimal RH & FOOT on 7-seg;
//                       release to display {R1_CNT, R2_CNT, DIFF_TENS, DIFF_ONES}
//   - LED[2:0]  : Algorithm 1 (2011) {FAIL, RETEST, PASS}
//   - LED[5:3]  : Algorithm 2 (2025) {FAIL, RETEST, PASS}
//   - LED[9:6]  : {OUTCOME_DIFF, BOTH_FAIL, BOTH_RETEST, BOTH_PASS}
//   - LED[13:10]: {ERROR_FLAG, SESSION_DONE, WAITING_RETEST, READY_FOR_SAMPLE}
//   - LED[15:14]: Active MODE[1:0] echo
//   - SEG[7:0], AN[3:0]: 4-digit Common-Anode (active-low) 7-segment display
//
// Timing Abstraction:
//   - At 50 MHz, WAIT_CYCLES = 100_000_000 (2.0 seconds) demonstrates the
//     1-hour clinical retest interval visibly during live board demonstration.
//
// Standard: Synthesizable Verilog-2001
// =============================================================================
`timescale 1ns / 1ps

module cchd_fpga_top #(
    parameter WAIT_CYCLES_FPGA = 100_000_000, // 2.0 s @ 50 MHz for live demo
    parameter DEBOUNCE_MAX     = 1_000_000    // 20 ms @ 50 MHz
)(
    input  wire        CLK_50MHZ,
    input  wire [15:0] SW,
    input  wire        BTN_START,
    input  wire        BTN_SAMPLE,
    input  wire        BTN_RESET,
    input  wire        BTN_DISP,

    output wire [15:0] LED,
    output reg  [7:0]  SEG,  // Active-low {DP, G, F, E, D, C, B, A}
    output reg  [3:0]  AN    // Active-low digit enables {AN3..AN0}
);

    // -------------------------------------------------------------------------
    // 1. Push-Button Synchronizers, 20 ms Debouncers & Rising-Edge Detectors
    // -------------------------------------------------------------------------
    wire start_pulse;
    wire sample_pulse;
    wire reset_level;
    wire disp_level;

    btn_debounce #(.DEBOUNCE_MAX(DEBOUNCE_MAX)) u_db_start (
        .clk(CLK_50MHZ), .btn_in(BTN_START), .btn_level(), .btn_posedge(start_pulse)
    );
    btn_debounce #(.DEBOUNCE_MAX(DEBOUNCE_MAX)) u_db_sample (
        .clk(CLK_50MHZ), .btn_in(BTN_SAMPLE), .btn_level(), .btn_posedge(sample_pulse)
    );
    btn_debounce #(.DEBOUNCE_MAX(DEBOUNCE_MAX)) u_db_reset (
        .clk(CLK_50MHZ), .btn_in(BTN_RESET), .btn_level(reset_level), .btn_posedge()
    );
    btn_debounce #(.DEBOUNCE_MAX(DEBOUNCE_MAX)) u_db_disp (
        .clk(CLK_50MHZ), .btn_in(BTN_DISP), .btn_level(disp_level), .btn_posedge()
    );

    // -------------------------------------------------------------------------
    // 2. Core CCHD Dual-Algorithm Screening Engine (Verified cchd_top)
    // -------------------------------------------------------------------------
    wire [1:0] alg1_result, alg2_result;
    wire [3:0] alg1_state, alg2_state;
    wire [1:0] alg1_retest_cnt, alg2_retest_cnt;
    wire [1:0] alg1_meas_cnt, alg2_meas_cnt;
    wire [6:0] spo2_diff;
    wire       comp_valid, both_pass, both_fail, both_retest, outcome_diff;
    wire       error_flag, waiting_retest, ready_for_sample, session_done;
    wire [2:0] sys_stage;
    wire [2:0] led_alg1, led_alg2;
    wire [6:0] diff_seg_tens, diff_seg_ones;

    cchd_top #(
        .WAIT_CYCLES   (WAIT_CYCLES_FPGA),
        .COUNTER_WIDTH (28)
    ) u_cchd_core (
        .CLK              (CLK_50MHZ),
        .RESET            (reset_level),
        .START            (start_pulse),
        .SAMPLE_VALID     (sample_pulse),
        .RH_SPO2          (SW[13:7]),
        .FOOT_SPO2        (SW[6:0]),
        .MODE             (SW[15:14]),
        .ALG1_RESULT      (alg1_result),
        .ALG2_RESULT      (alg2_result),
        .ALG1_STATE       (alg1_state),
        .ALG2_STATE       (alg2_state),
        .ALG1_RETEST_CNT  (alg1_retest_cnt),
        .ALG2_RETEST_CNT  (alg2_retest_cnt),
        .ALG1_MEAS_CNT    (alg1_meas_cnt),
        .ALG2_MEAS_CNT    (alg2_meas_cnt),
        .SPO2_DIFF        (spo2_diff),
        .COMP_VALID       (comp_valid),
        .BOTH_PASS        (both_pass),
        .BOTH_FAIL        (both_fail),
        .BOTH_RETEST      (both_retest),
        .OUTCOME_DIFF     (outcome_diff),
        .ERROR_FLAG       (error_flag),
        .WAITING_RETEST   (waiting_retest),
        .READY_FOR_SAMPLE (ready_for_sample),
        .SESSION_DONE     (session_done),
        .SYS_STAGE        (sys_stage),
        .LED_ALG1         (led_alg1),
        .LED_ALG2         (led_alg2),
        .DIFF_SEG_TENS    (diff_seg_tens),
        .DIFF_SEG_ONES    (diff_seg_ones)
    );

    // -------------------------------------------------------------------------
    // 3. 16-LED Status Mapping
    // -------------------------------------------------------------------------
    assign LED[2:0]   = led_alg1;          // {FAIL, RETEST, PASS} Alg 1 (2011)
    assign LED[5:3]   = led_alg2;          // {FAIL, RETEST, PASS} Alg 2 (2025)
    assign LED[6]     = both_pass;
    assign LED[7]     = both_retest;
    assign LED[8]     = both_fail;
    assign LED[9]     = outcome_diff;      // Highlights 2011 vs 2025 divergence
    assign LED[10]    = ready_for_sample;
    assign LED[11]    = waiting_retest;
    assign LED[12]    = session_done;
    assign LED[13]    = error_flag;
    assign LED[15:14] = SW[15:14];

    // -------------------------------------------------------------------------
    // 4. 4-Digit Common-Anode 7-Segment Multiplexer (~190 Hz refresh @ 50 MHz)
    // -------------------------------------------------------------------------
    reg [17:0] refresh_cnt;
    always @(posedge CLK_50MHZ) begin
        if (reset_level)
            refresh_cnt <= 18'd0;
        else
            refresh_cnt <= refresh_cnt + 18'd1;
    end
    wire [1:0] active_digit = refresh_cnt[17:16];

    // Helper 7-seg patterns for retest counts & live switch preview
    function [6:0] hex_to_7seg;
        input [3:0] d;
        begin
            case (d)
                4'd0: hex_to_7seg = 7'b1000000;
                4'd1: hex_to_7seg = 7'b1111001;
                4'd2: hex_to_7seg = 7'b0100100;
                4'd3: hex_to_7seg = 7'b0110000;
                4'd4: hex_to_7seg = 7'b0011001;
                4'd5: hex_to_7seg = 7'b0010010;
                4'd6: hex_to_7seg = 7'b0000010;
                4'd7: hex_to_7seg = 7'b1111000;
                4'd8: hex_to_7seg = 7'b0000000;
                4'd9: hex_to_7seg = 7'b0010000;
                default: hex_to_7seg = 7'b0111111;
            endcase
        end
    endfunction

    // Binary-to-BCD preview for live switch RH_SPO2 and FOOT_SPO2 when BTN_DISP held
    wire [6:0] rh_seg_t, rh_seg_o, ft_seg_t, ft_seg_o;
    output_decoder u_rh_preview (
        .alg1_result(2'b00), .alg2_result(2'b00), .diff_in(SW[13:7]),
        .error_flag(SW[13:7] > 7'd100),
        .led_alg1(), .led_alg2(), .diff_seg_tens(rh_seg_t), .diff_seg_ones(rh_seg_o)
    );
    output_decoder u_ft_preview (
        .alg1_result(2'b00), .alg2_result(2'b00), .diff_in(SW[6:0]),
        .error_flag(SW[6:0] > 7'd100),
        .led_alg1(), .led_alg2(), .diff_seg_tens(ft_seg_t), .diff_seg_ones(ft_seg_o)
    );

    reg [6:0] seg_d3, seg_d2, seg_d1, seg_d0;
    always @(*) begin
        if (disp_level) begin
            // Hold BTN_DISP: preview decimal RH (left 2 digits) & FOOT (right 2 digits)
            seg_d3 = rh_seg_t;
            seg_d2 = rh_seg_o;
            seg_d1 = ft_seg_t;
            seg_d0 = ft_seg_o;
        end else begin
            // Default: {ALG1_RETEST_CNT, ALG2_RETEST_CNT, DIFF_TENS, DIFF_ONES}
            seg_d3 = hex_to_7seg({2'b00, alg1_retest_cnt});
            seg_d2 = hex_to_7seg({2'b00, alg2_retest_cnt});
            seg_d1 = diff_seg_tens;
            seg_d0 = diff_seg_ones;
        end
    end

    // EDGE Artix-7 uses inverting anode drivers: AN[3:0] is ACTIVE-HIGH (1=ON),
    // while SEG[7:0] cathodes are ACTIVE-LOW (0=ON).
    always @(*) begin
        AN  = 4'b0000;
        SEG = 8'b1111_1111;
        case (active_digit)
            2'd0: begin AN = 4'b0001; SEG = {1'b1, seg_d0}; end
            2'd1: begin AN = 4'b0010; SEG = {1'b1, seg_d1}; end
            2'd2: begin AN = 4'b0100; SEG = {1'b0, seg_d2}; end // DP separates counts & diff
            2'd3: begin AN = 4'b1000; SEG = {1'b1, seg_d3}; end
        endcase
    end

endmodule

// =============================================================================
// Helper Module: btn_debounce (2-FF Synchronizer + Counter Debouncer)
// =============================================================================
module btn_debounce #(
    parameter DEBOUNCE_MAX = 1_000_000
)(
    input  wire clk,
    input  wire btn_in,
    output reg  btn_level,
    output reg  btn_posedge
);
    reg sync_0, sync_1;
    reg [20:0] cnt;
    reg prev_level;

    always @(posedge clk) begin
        sync_0 <= btn_in;
        sync_1 <= sync_0;

        if (sync_1 == btn_level) begin
            cnt <= 21'd0;
        end else begin
            if (cnt >= DEBOUNCE_MAX) begin
                btn_level <= sync_1;
                cnt       <= 21'd0;
            end else begin
                cnt <= cnt + 21'd1;
            end
        end

        prev_level  <= btn_level;
        btn_posedge <= btn_level & (~prev_level);
    end
endmodule
