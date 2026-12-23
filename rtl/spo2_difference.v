// =============================================================================
// Module: spo2_difference (Module B)
// Description:
//   Pure combinational circuit that computes the unsigned absolute difference
//   between preductal (Right Hand) and postductal (Foot) SpO2 measurements:
//       DIFF = |RH_SPO2 - FOOT_SPO2|
//
// Hardware Architecture (ADDC):
//   - Two 7-bit unsigned binary subtractors realized via two's-complement
//     addition (A + ~B + 1):
//       1) {c_rf, diff_rf} = rh_spo2 + (~foot_spo2) + 1'b1
//          Carry-out c_rf == 1 iff rh_spo2 >= foot_spo2 (no borrow).
//       2) diff_fr = foot_spo2 + (~rh_spo2) + 1'b1
//   - 7-bit 2:1 Multiplexer controlled by rh_ge_foot (c_rf) selects the
//     non-negative difference with zero possibility of arithmetic overflow.
//
// Standard: Synthesizable Verilog-2001
// =============================================================================
`timescale 1ns / 1ps

module spo2_difference #(
    parameter SPO2_WIDTH = 7
)(
    input  wire [SPO2_WIDTH-1:0] rh_spo2,
    input  wire [SPO2_WIDTH-1:0] foot_spo2,

    output wire [SPO2_WIDTH-1:0] diff_out,
    output wire                  rh_ge_foot
);

    // 7-bit two's-complement subtractor 1: RH - FOOT
    // Extended to 8 bits to extract carry-out c_rf (1 => RH >= FOOT)
    wire [SPO2_WIDTH:0]   sub_rf_ext;
    wire [SPO2_WIDTH-1:0] diff_rf;

    // 7-bit two's-complement subtractor 2: FOOT - RH
    wire [SPO2_WIDTH-1:0] diff_fr;

    assign sub_rf_ext = {1'b0, rh_spo2} + {1'b0, ~foot_spo2} + {{SPO2_WIDTH{1'b0}}, 1'b1};
    assign rh_ge_foot = sub_rf_ext[SPO2_WIDTH];
    assign diff_rf    = sub_rf_ext[SPO2_WIDTH-1:0];

    assign diff_fr    = foot_spo2 + (~rh_spo2) + {{(SPO2_WIDTH-1){1'b0}}, 1'b1};

    // 7-bit 2:1 Multiplexer selecting |RH - FOOT|
    assign diff_out   = rh_ge_foot ? diff_rf : diff_fr;

endmodule
