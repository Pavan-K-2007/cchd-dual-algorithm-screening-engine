// =============================================================================
// Module: output_decoder (Module H — Display & Status Decoder)
// Description:
//   Pure combinational decoder converting:
//     1) 2-bit algorithm results into 3-bit status LEDs {FAIL, RETEST, PASS}
//     2) 7-bit unsigned SpO2 absolute difference (0..100) into two 7-segment
//        display patterns (active-low {g,f,e,d,c,b,a} for common-anode FPGA
//        displays such as Digilent Basys 3 / Nexys A7).
//
// Standard: Synthesizable Verilog-2001
// =============================================================================
`timescale 1ns / 1ps

module output_decoder (
    input  wire [1:0] alg1_result,
    input  wire [1:0] alg2_result,
    input  wire [6:0] diff_in,
    input  wire       error_flag,

    output reg  [2:0] led_alg1,      // {FAIL_LED, RETEST_LED, PASS_LED}
    output reg  [2:0] led_alg2,      // {FAIL_LED, RETEST_LED, PASS_LED}
    output reg  [6:0] diff_seg_tens, // Active-low 7-seg {g,f,e,d,c,b,a}
    output reg  [6:0] diff_seg_ones  // Active-low 7-seg {g,f,e,d,c,b,a}
);

    localparam [1:0] RES_NONE   = 2'b00;
    localparam [1:0] RES_PASS   = 2'b01;
    localparam [1:0] RES_RETEST = 2'b10;
    localparam [1:0] RES_FAIL   = 2'b11;

    // 7-Segment Active-Low Encoding {g,f,e,d,c,b,a}
    localparam [6:0] SEG_0     = 7'b1000000;
    localparam [6:0] SEG_1     = 7'b1111001;
    localparam [6:0] SEG_2     = 7'b0100100;
    localparam [6:0] SEG_3     = 7'b0110000;
    localparam [6:0] SEG_4     = 7'b0011001;
    localparam [6:0] SEG_5     = 7'b0010010;
    localparam [6:0] SEG_6     = 7'b0000010;
    localparam [6:0] SEG_7     = 7'b1111000;
    localparam [6:0] SEG_8     = 7'b0000000;
    localparam [6:0] SEG_9     = 7'b0010000;
    localparam [6:0] SEG_E     = 7'b0000110; // 'E' for Error
    localparam [6:0] SEG_DASH  = 7'b0111111; // '-' for Overflow/100

    // -------------------------------------------------------------------------
    // 2-to-3 Status LED Decoders (Gated by ~error_flag)
    // -------------------------------------------------------------------------
    always @(*) begin
        if (error_flag) begin
            led_alg1 = 3'b000;
            led_alg2 = 3'b000;
        end else begin
            case (alg1_result)
                RES_PASS:   led_alg1 = 3'b001;
                RES_RETEST: led_alg1 = 3'b010;
                RES_FAIL:   led_alg1 = 3'b100;
                default:    led_alg1 = 3'b000;
            endcase

            case (alg2_result)
                RES_PASS:   led_alg2 = 3'b001;
                RES_RETEST: led_alg2 = 3'b010;
                RES_FAIL:   led_alg2 = 3'b100;
                default:    led_alg2 = 3'b000;
            endcase
        end
    end

    // -------------------------------------------------------------------------
    // Binary-to-BCD Conversion (0..99) + 7-Segment Decoding
    // Uses synthesizable iterative subtraction (double-dabble / BCD tens/ones)
    // -------------------------------------------------------------------------
    reg [3:0] bcd_tens;
    reg [3:0] bcd_ones;
    reg [6:0] rem;

    function [6:0] bcd_to_7seg;
        input [3:0] digit;
        begin
            case (digit)
                4'd0: bcd_to_7seg = SEG_0;
                4'd1: bcd_to_7seg = SEG_1;
                4'd2: bcd_to_7seg = SEG_2;
                4'd3: bcd_to_7seg = SEG_3;
                4'd4: bcd_to_7seg = SEG_4;
                4'd5: bcd_to_7seg = SEG_5;
                4'd6: bcd_to_7seg = SEG_6;
                4'd7: bcd_to_7seg = SEG_7;
                4'd8: bcd_to_7seg = SEG_8;
                4'd9: bcd_to_7seg = SEG_9;
                default: bcd_to_7seg = SEG_DASH;
            endcase
        end
    endfunction

    always @(*) begin
        bcd_tens = 4'd0;
        bcd_ones = 4'd0;
        rem      = diff_in;

        if (error_flag) begin
            diff_seg_tens = SEG_E;
            diff_seg_ones = SEG_E;
        end else if (diff_in >= 7'd100) begin
            // 2-digit display indicates saturation for exact 100% difference
            diff_seg_tens = SEG_DASH;
            diff_seg_ones = SEG_DASH;
        end else begin
            // Synthesizable cascaded decimal comparison for 0..99
            if (rem >= 7'd90)      begin bcd_tens = 4'd9; rem = rem - 7'd90; end
            else if (rem >= 7'd80) begin bcd_tens = 4'd8; rem = rem - 7'd80; end
            else if (rem >= 7'd70) begin bcd_tens = 4'd7; rem = rem - 7'd70; end
            else if (rem >= 7'd60) begin bcd_tens = 4'd6; rem = rem - 7'd60; end
            else if (rem >= 7'd50) begin bcd_tens = 4'd5; rem = rem - 7'd50; end
            else if (rem >= 7'd40) begin bcd_tens = 4'd4; rem = rem - 7'd40; end
            else if (rem >= 7'd30) begin bcd_tens = 4'd3; rem = rem - 7'd30; end
            else if (rem >= 7'd20) begin bcd_tens = 4'd2; rem = rem - 7'd20; end
            else if (rem >= 7'd10) begin bcd_tens = 4'd1; rem = rem - 7'd10; end
            else                   begin bcd_tens = 4'd0; end

            bcd_ones      = rem[3:0];
            diff_seg_tens = bcd_to_7seg(bcd_tens);
            diff_seg_ones = bcd_to_7seg(bcd_ones);
        end
    end

endmodule
