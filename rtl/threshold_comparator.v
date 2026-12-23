// =============================================================================
// Module: threshold_comparator (Module C)
// Description:
//   Pure combinational magnitude comparator bank generating all clinical
//   threshold flags required by both CCHD screening algorithms:
//     - SpO2 < 90%  (immediate fail threshold)
//     - SpO2 < 95%  and SpO2 >= 95% (passing / retest boundary)
//     - DIFF > 3%   and DIFF <= 3%  (preductal-postductal differential cutoff)
//
// Hardware Architecture (ADDC):
//   Uses the minimized gate-level Boolean equations derived in Phase 3 for
//   7-bit unsigned inputs (90 = 7'b101_1010, 95 = 7'b101_1111, 3 = 7'b000_0011):
//     - X >= 95 : b6 & (b5 | (b4 & b3 & b2 & b1 & b0))
//     - X >= 90 : b6 & (b5 | (b4 & b3 & (b2 | b1)))
//     - D > 3   : d6 | d5 | d4 | d3 | d2
//   Complementary flags are formed with inverters for minimal gate count.
//
// Standard: Synthesizable Verilog-2001
// =============================================================================
`timescale 1ns / 1ps

module threshold_comparator (
    input  wire [6:0] rh_spo2,
    input  wire [6:0] foot_spo2,
    input  wire [6:0] diff_in,

    output wire       rh_lt_90,
    output wire       foot_lt_90,
    output wire       rh_lt_95,
    output wire       foot_lt_95,
    output wire       rh_ge_95,
    output wire       foot_ge_95,
    output wire       diff_gt_3,
    output wire       diff_le_3
);

    wire rh_ge_90;
    wire foot_ge_90;

    // -------------------------------------------------------------------------
    // Right-Hand SpO2 Threshold Comparators (90 = 7'b101_1010, 95 = 7'b101_1111)
    // -------------------------------------------------------------------------
    assign rh_ge_90 = rh_spo2[6] & (rh_spo2[5] |
                      (rh_spo2[4] & rh_spo2[3] & (rh_spo2[2] | rh_spo2[1])));
    assign rh_lt_90 = ~rh_ge_90;

    assign rh_ge_95 = rh_spo2[6] & (rh_spo2[5] |
                      (rh_spo2[4] & rh_spo2[3] & rh_spo2[2] & rh_spo2[1] & rh_spo2[0]));
    assign rh_lt_95 = ~rh_ge_95;

    // -------------------------------------------------------------------------
    // Foot SpO2 Threshold Comparators
    // -------------------------------------------------------------------------
    assign foot_ge_90 = foot_spo2[6] & (foot_spo2[5] |
                        (foot_spo2[4] & foot_spo2[3] & (foot_spo2[2] | foot_spo2[1])));
    assign foot_lt_90 = ~foot_ge_90;

    assign foot_ge_95 = foot_spo2[6] & (foot_spo2[5] |
                        (foot_spo2[4] & foot_spo2[3] & foot_spo2[2] & foot_spo2[1] & foot_spo2[0]));
    assign foot_lt_95 = ~foot_ge_95;

    // -------------------------------------------------------------------------
    // Absolute Difference Comparator (3 = 7'b000_0011 -> D > 3 iff any upper bit is 1)
    // -------------------------------------------------------------------------
    assign diff_gt_3 = |diff_in[6:2];
    assign diff_le_3 = ~diff_gt_3;

endmodule
