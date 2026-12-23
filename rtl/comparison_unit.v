// =============================================================================
// Module: comparison_unit (Module G)
// Description:
//   Pure combinational comparator that compares the independent screening
//   outcomes of Algorithm 1 (2011 AAP) and Algorithm 2 (2025 AAP) in Dual Mode.
//
// Result Encoding (2-bit):
//   2'b00 = NONE, 2'b01 = PASS, 2'b10 = RETEST, 2'b11 = FAIL
//
// Mode Encoding (2-bit):
//   2'b00 = Dual Mode, 2'b01 = Alg 1 Only, 2'b10 = Alg 2 Only, 2'b11 = Dual Mode
//
// Standard: Synthesizable Verilog-2001
// =============================================================================
`timescale 1ns / 1ps

module comparison_unit (
    input  wire [1:0] mode_reg,
    input  wire [1:0] alg1_result,
    input  wire [1:0] alg2_result,
    input  wire       sys_error,

    output wire       comp_valid,
    output wire       both_pass,
    output wire       both_fail,
    output wire       both_retest,
    output wire       outcome_diff
);

    localparam [1:0] RES_NONE   = 2'b00;
    localparam [1:0] RES_PASS   = 2'b01;
    localparam [1:0] RES_RETEST = 2'b10;
    localparam [1:0] RES_FAIL   = 2'b11;

    // Dual mode active when mode_reg is 2'b00 or 2'b11 (XNOR of mode bits)
    wire dual_mode;
    wire alg1_has_res;
    wire alg2_has_res;

    assign dual_mode    = ~(mode_reg[1] ^ mode_reg[0]);
    assign alg1_has_res = (alg1_result != RES_NONE);
    assign alg2_has_res = (alg2_result != RES_NONE);

    assign comp_valid   = dual_mode & (~sys_error) & alg1_has_res & alg2_has_res;

    assign both_pass    = comp_valid & (alg1_result == RES_PASS)   & (alg2_result == RES_PASS);
    assign both_fail    = comp_valid & (alg1_result == RES_FAIL)   & (alg2_result == RES_FAIL);
    assign both_retest  = comp_valid & (alg1_result == RES_RETEST) & (alg2_result == RES_RETEST);
    assign outcome_diff = comp_valid & (alg1_result != alg2_result);

endmodule
