// =============================================================================
// Module: input_interface (Module A)
// Description:
//   Accepts 7-bit unsigned SpO2 inputs (RH_SPO2 and FOOT_SPO2), validates that
//   both lie within the permitted range [0, 100], and captures valid readings
//   into synchronous D-flip-flop registers on capture_en.
//
// Hardware Architecture (ADDC):
//   - Combinational range validator implementing the minimized Boolean equation:
//       X_gt_100 = b6 & b5 & (b4 | b3 | (b2 & (b1 | b0)))
//     (100 decimal = 7'b110_0100; values 101..127 assert invalid_comb)
//   - Two 7-bit synchronous D-FF registers for valid RH and Foot SpO2 values.
//   - Synchronous 1-bit input_error flag and 1-bit sample_captured pulse.
//
// Standard: Synthesizable Verilog-2001
// =============================================================================
`timescale 1ns / 1ps

module input_interface #(
    parameter SPO2_WIDTH = 7
)(
    input  wire                  clk,
    input  wire                  reset,          // Synchronous active-high reset
    input  wire                  capture_en,     // Capture strobe from control_unit
    input  wire                  clear_error,    // Clears latched error on new session
    input  wire [SPO2_WIDTH-1:0] rh_spo2_in,     // Preductal SpO2 (Right Hand)
    input  wire [SPO2_WIDTH-1:0] foot_spo2_in,   // Postductal SpO2 (Foot)

    output reg  [SPO2_WIDTH-1:0] rh_spo2_reg,    // Registered valid RH SpO2
    output reg  [SPO2_WIDTH-1:0] foot_spo2_reg,  // Registered valid Foot SpO2
    output reg                   input_error,    // High when an invalid (>100) sample is captured
    output reg                   sample_captured // 1-cycle pulse after valid sample capture
);

    // -------------------------------------------------------------------------
    // Combinational Range Validation Logic (Gate-Level Minimized X > 100)
    // 100 = 7'b110_0100 -> X > 100 iff b6 & b5 & (b4 | b3 | (b2 & (b1 | b0)))
    // -------------------------------------------------------------------------
    wire rh_gt_100;
    wire foot_gt_100;
    wire invalid_comb;

    assign rh_gt_100   = rh_spo2_in[6] & rh_spo2_in[5] &
                         (rh_spo2_in[4] | rh_spo2_in[3] |
                         (rh_spo2_in[2] & (rh_spo2_in[1] | rh_spo2_in[0])));

    assign foot_gt_100 = foot_spo2_in[6] & foot_spo2_in[5] &
                         (foot_spo2_in[4] | foot_spo2_in[3] |
                         (foot_spo2_in[2] & (foot_spo2_in[1] | foot_spo2_in[0])));

    assign invalid_comb = rh_gt_100 | foot_gt_100;

    // -------------------------------------------------------------------------
    // Sequential Input Registers & Error/Capture Status Flip-Flops
    // Invalid readings are NEVER loaded into the valid SpO2 registers.
    // -------------------------------------------------------------------------
    always @(posedge clk) begin
        if (reset) begin
            rh_spo2_reg     <= {SPO2_WIDTH{1'b0}};
            foot_spo2_reg   <= {SPO2_WIDTH{1'b0}};
            input_error     <= 1'b0;
            sample_captured <= 1'b0;
        end else begin
            // Default: single-cycle pulse de-asserts automatically
            sample_captured <= 1'b0;

            if (clear_error) begin
                input_error <= 1'b0;
            end

            if (capture_en) begin
                if (invalid_comb) begin
                    // Reject invalid measurement (>100) and raise error flag
                    input_error     <= 1'b1;
                    sample_captured <= 1'b0;
                end else begin
                    // Capture valid measurements into 7-bit D-FF registers
                    rh_spo2_reg     <= rh_spo2_in;
                    foot_spo2_reg   <= foot_spo2_in;
                    input_error     <= 1'b0;
                    sample_captured <= 1'b1;
                end
            end
        end
    end

endmodule
