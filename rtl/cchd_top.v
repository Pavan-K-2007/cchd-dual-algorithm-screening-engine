// =============================================================================
// Module: cchd_top (Top-Level Dual-Algorithm CCHD Screening Engine)
// Description:
//   Integrates all hardware modules (Modules A through H + timer_counter):
//     - Module A: input_interface      (7-bit SpO2 capture + >100 validation)
//     - Module B: spo2_difference      (DIFF = |RH_SPO2 - FOOT_SPO2|)
//     - Module C: threshold_comparator (<90, <95, >=95, >3, <=3)
//     - Module D: algorithm_2011       (Independent 2011 AAP FSM + Cnt Max=2)
//     - Module E: algorithm_updated    (Independent 2025 AAP FSM + Cnt Max=1)
//     - Module F: control_unit + timer_counter (Session & 1-hr sim wait)
//     - Module G: comparison_unit      (BOTH_PASS/FAIL/RETEST/OUTCOME_DIFF)
//     - Module H: output_decoder       (LEDs + Dual 7-Segment Difference)
//
// Academic Disclaimer:
//   Undergraduate ADDC digital circuit design demonstration ONLY.
//   NOT a clinically validated medical device.
//
// Standard: Synthesizable Verilog-2001
// =============================================================================
`timescale 1ns / 1ps

module cchd_top #(
    parameter WAIT_CYCLES   = 10,
    parameter COUNTER_WIDTH = 16
)(
    // Primary System Inputs
    input  wire       CLK,
    input  wire       RESET,
    input  wire       START,
    input  wire       SAMPLE_VALID,
    input  wire [6:0] RH_SPO2,
    input  wire [6:0] FOOT_SPO2,
    input  wire [1:0] MODE,

    // Independent Algorithm Outcomes & Counters
    output wire [1:0] ALG1_RESULT,
    output wire [1:0] ALG2_RESULT,
    output wire [3:0] ALG1_STATE,
    output wire [3:0] ALG2_STATE,
    output wire [1:0] ALG1_RETEST_CNT,
    output wire [1:0] ALG2_RETEST_CNT,
    output wire [1:0] ALG1_MEAS_CNT,
    output wire [1:0] ALG2_MEAS_CNT,

    // Datapath & Comparison Outputs
    output wire [6:0] SPO2_DIFF,
    output wire       COMP_VALID,
    output wire       BOTH_PASS,
    output wire       BOTH_FAIL,
    output wire       BOTH_RETEST,
    output wire       OUTCOME_DIFF,

    // System Status & Display Outputs
    output wire       ERROR_FLAG,
    output wire       WAITING_RETEST,
    output wire       READY_FOR_SAMPLE,
    output wire       SESSION_DONE,
    output wire [2:0] SYS_STAGE,
    output wire [2:0] LED_ALG1,
    output wire [2:0] LED_ALG2,
    output wire [6:0] DIFF_SEG_TENS,
    output wire [6:0] DIFF_SEG_ONES
);

    // -------------------------------------------------------------------------
    // Internal Interconnect Wires
    // -------------------------------------------------------------------------
    // Module A <-> Datapath & Control
    wire [6:0] rh_reg;
    wire [6:0] foot_reg;
    wire       input_error;
    wire       sample_captured;

    // Module B <-> Module C
    wire       rh_ge_foot;

    // Module C -> Modules D & E (Threshold Flags)
    wire       rh_lt_90;
    wire       foot_lt_90;
    wire       rh_lt_95;
    wire       foot_lt_95;
    wire       rh_ge_95;
    wire       foot_ge_95;
    wire       diff_gt_3;
    wire       diff_le_3;

    // Module F <-> All Sequential Subsystems
    wire [1:0] mode_reg;
    wire       session_start;
    wire       alg1_en_start;
    wire       alg2_en_start;
    wire       capture_en;
    wire       clear_error;
    wire       eval_strobe;
    wire       sys_error;
    wire       timer_start;
    wire       timer_abort;
    wire       timer_busy;
    wire       timer_done;
    wire       retest_ready;

    // Modules D & E -> Module F
    wire       alg1_need_retest;
    wire       alg1_done;
    wire       alg1_error;
    wire       alg2_need_retest;
    wire       alg2_done;
    wire       alg2_error;

    // -------------------------------------------------------------------------
    // Module A: Input Interface (Range Validation + Input Registers)
    // -------------------------------------------------------------------------
    input_interface #(
        .SPO2_WIDTH (7)
    ) u_input_interface (
        .clk             (CLK),
        .reset           (RESET),
        .capture_en      (capture_en),
        .clear_error     (clear_error),
        .rh_spo2_in      (RH_SPO2),
        .foot_spo2_in    (FOOT_SPO2),
        .rh_spo2_reg     (rh_reg),
        .foot_spo2_reg   (foot_reg),
        .input_error     (input_error),
        .sample_captured (sample_captured)
    );

    // -------------------------------------------------------------------------
    // Module B: Absolute Difference Calculator (DIFF = |RH - FOOT|)
    // -------------------------------------------------------------------------
    spo2_difference #(
        .SPO2_WIDTH (7)
    ) u_spo2_difference (
        .rh_spo2    (rh_reg),
        .foot_spo2  (foot_reg),
        .diff_out   (SPO2_DIFF),
        .rh_ge_foot (rh_ge_foot)
    );

    // -------------------------------------------------------------------------
    // Module C: Threshold Comparator Unit (<90, <95, >=95, >3, <=3)
    // -------------------------------------------------------------------------
    threshold_comparator u_threshold_comparator (
        .rh_spo2    (rh_reg),
        .foot_spo2  (foot_reg),
        .diff_in    (SPO2_DIFF),
        .rh_lt_90   (rh_lt_90),
        .foot_lt_90 (foot_lt_90),
        .rh_lt_95   (rh_lt_95),
        .foot_lt_95 (foot_lt_95),
        .rh_ge_95   (rh_ge_95),
        .foot_ge_95 (foot_ge_95),
        .diff_gt_3  (diff_gt_3),
        .diff_le_3  (diff_le_3)
    );

    // -------------------------------------------------------------------------
    // Module D: Independent Algorithm 1 Engine (2011 AAP — Max 2 Retests)
    // -------------------------------------------------------------------------
    algorithm_2011 #(
        .MAX_RETESTS (2'd2)
    ) u_algorithm_2011 (
        .clk             (CLK),
        .reset           (RESET),
        .session_start   (session_start),
        .engine_en_start (alg1_en_start),
        .eval_strobe     (eval_strobe),
        .retest_ready    (retest_ready),
        .sys_error       (sys_error),
        .rh_lt_90        (rh_lt_90),
        .foot_lt_90      (foot_lt_90),
        .rh_ge_95        (rh_ge_95),
        .foot_ge_95      (foot_ge_95),
        .diff_le_3       (diff_le_3),
        .diff_gt_3       (diff_gt_3),
        .result          (ALG1_RESULT),
        .state_out       (ALG1_STATE),
        .retest_cnt      (ALG1_RETEST_CNT),
        .meas_cnt        (ALG1_MEAS_CNT),
        .need_retest     (alg1_need_retest),
        .done            (alg1_done),
        .error_out       (alg1_error)
    );

    // -------------------------------------------------------------------------
    // Module E: Independent Algorithm 2 Engine (2025 AAP — Max 1 Retest)
    // -------------------------------------------------------------------------
    algorithm_updated #(
        .MAX_RETESTS (2'd1)
    ) u_algorithm_updated (
        .clk             (CLK),
        .reset           (RESET),
        .session_start   (session_start),
        .engine_en_start (alg2_en_start),
        .eval_strobe     (eval_strobe),
        .retest_ready    (retest_ready),
        .sys_error       (sys_error),
        .rh_lt_90        (rh_lt_90),
        .foot_lt_90      (foot_lt_90),
        .rh_ge_95        (rh_ge_95),
        .foot_ge_95      (foot_ge_95),
        .diff_le_3       (diff_le_3),
        .diff_gt_3       (diff_gt_3),
        .result          (ALG2_RESULT),
        .state_out       (ALG2_STATE),
        .retest_cnt      (ALG2_RETEST_CNT),
        .meas_cnt        (ALG2_MEAS_CNT),
        .need_retest     (alg2_need_retest),
        .done            (alg2_done),
        .error_out       (alg2_error)
    );

    // -------------------------------------------------------------------------
    // Parameterized Retest Interval Timer (1-hr Clinical Wait Abstraction)
    // -------------------------------------------------------------------------
    timer_counter #(
        .WAIT_CYCLES   (WAIT_CYCLES),
        .COUNTER_WIDTH (COUNTER_WIDTH)
    ) u_timer_counter (
        .clk         (CLK),
        .reset       (RESET),
        .start_timer (timer_start),
        .abort_timer (timer_abort),
        .timer_busy  (timer_busy),
        .timer_done  (timer_done)
    );

    // -------------------------------------------------------------------------
    // Module F: Top-Level Control Unit
    // -------------------------------------------------------------------------
    control_unit u_control_unit (
        .clk              (CLK),
        .reset            (RESET),
        .start            (START),
        .sample_valid     (SAMPLE_VALID),
        .mode_in          (MODE),
        .input_error      (input_error),
        .sample_captured  (sample_captured),
        .timer_done       (timer_done),
        .alg1_need_retest (alg1_need_retest),
        .alg1_done        (alg1_done),
        .alg2_need_retest (alg2_need_retest),
        .alg2_done        (alg2_done),
        .mode_reg         (mode_reg),
        .session_start    (session_start),
        .alg1_en_start    (alg1_en_start),
        .alg2_en_start    (alg2_en_start),
        .capture_en       (capture_en),
        .clear_error      (clear_error),
        .eval_strobe      (eval_strobe),
        .sys_error        (sys_error),
        .timer_start      (timer_start),
        .timer_abort      (timer_abort),
        .retest_ready     (retest_ready),
        .sys_stage        (SYS_STAGE),
        .ready_for_sample (READY_FOR_SAMPLE),
        .waiting_retest   (WAITING_RETEST),
        .session_done     (SESSION_DONE),
        .error_flag       (ERROR_FLAG)
    );

    // -------------------------------------------------------------------------
    // Module G: Dual-Algorithm Comparison Unit
    // -------------------------------------------------------------------------
    comparison_unit u_comparison_unit (
        .mode_reg     (mode_reg),
        .alg1_result  (ALG1_RESULT),
        .alg2_result  (ALG2_RESULT),
        .sys_error    (ERROR_FLAG),
        .comp_valid   (COMP_VALID),
        .both_pass    (BOTH_PASS),
        .both_fail    (BOTH_FAIL),
        .both_retest  (BOTH_RETEST),
        .outcome_diff (OUTCOME_DIFF)
    );

    // -------------------------------------------------------------------------
    // Module H: Output Decoder (Status LEDs + Dual 7-Segment Display)
    // -------------------------------------------------------------------------
    output_decoder u_output_decoder (
        .alg1_result   (ALG1_RESULT),
        .alg2_result   (ALG2_RESULT),
        .diff_in       (SPO2_DIFF),
        .error_flag    (ERROR_FLAG),
        .led_alg1      (LED_ALG1),
        .led_alg2      (LED_ALG2),
        .diff_seg_tens (DIFF_SEG_TENS),
        .diff_seg_ones (DIFF_SEG_ONES)
    );

endmodule
