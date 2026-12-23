// =============================================================================
// Module: timer_counter (Retest Interval Timer)
// Description:
//   Parameterized synchronous up-counter representing the clinical 1-hour
//   waiting interval between consecutive CCHD pulse-oximetry measurements.
//
// Timing Abstraction Notice:
//   - Real-world clinical interval: 1 hour (3,600 seconds).
//   - Simulation default: WAIT_CYCLES = 10 clock cycles for fast, readable
//     waveform verification.
//   - Configurable via parameters WAIT_CYCLES and COUNTER_WIDTH.
//
// Standard: Synthesizable Verilog-2001
// =============================================================================
`timescale 1ns / 1ps

module timer_counter #(
    parameter WAIT_CYCLES   = 10,
    parameter COUNTER_WIDTH = 16
)(
    input  wire clk,
    input  wire reset,       // Synchronous active-high reset
    input  wire start_timer, // 1-cycle strobe to begin countdown/count-up
    input  wire abort_timer, // Aborts active wait (e.g., on new session/error)

    output reg  timer_busy,  // High while waiting interval is in progress
    output reg  timer_done   // 1-cycle pulse when WAIT_CYCLES have elapsed
);

    reg [COUNTER_WIDTH-1:0] count;

    localparam [COUNTER_WIDTH-1:0] TARGET_COUNT =
        (WAIT_CYCLES > 1) ? (WAIT_CYCLES - 1) : 1;

    always @(posedge clk) begin
        if (reset || abort_timer) begin
            count      <= {COUNTER_WIDTH{1'b0}};
            timer_busy <= 1'b0;
            timer_done <= 1'b0;
        end else begin
            timer_done <= 1'b0; // Default: single-cycle pulse

            if (start_timer && !timer_busy) begin
                if (WAIT_CYCLES <= 1) begin
                    count      <= {COUNTER_WIDTH{1'b0}};
                    timer_busy <= 1'b0;
                    timer_done <= 1'b1;
                end else begin
                    count      <= {COUNTER_WIDTH{1'b0}};
                    timer_busy <= 1'b1;
                end
            end else if (timer_busy) begin
                if (count == TARGET_COUNT) begin
                    count      <= {COUNTER_WIDTH{1'b0}};
                    timer_busy <= 1'b0;
                    timer_done <= 1'b1;
                end else begin
                    count <= count + {{(COUNTER_WIDTH-1){1'b0}}, 1'b1};
                end
            end
        end
    end

endmodule
