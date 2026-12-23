// =============================================================================
// Testbench: tb_algorithm_updated
// Description:
//   Standalone unit testbench for Module E (algorithm_updated — 2025 AAP Engine)
//   integrated with spo2_difference and threshold_comparator to verify all
//   2025 decision rules (BOTH >= 95%), boundary values, and 1-retest limit.
// =============================================================================
`timescale 1ns / 1ps

module tb_algorithm_updated;

    reg        clk;
    reg        reset;
    reg        session_start;
    reg        engine_en_start;
    reg        eval_strobe;
    reg        retest_ready;
    reg        sys_error;
    reg  [6:0] rh_spo2;
    reg  [6:0] foot_spo2;

    wire [6:0] diff_out;
    wire       rh_ge_foot;
    wire       rh_lt_90, foot_lt_90, rh_lt_95, foot_lt_95;
    wire       rh_ge_95, foot_ge_95, diff_gt_3, diff_le_3;

    wire [1:0] result;
    wire [3:0] state_out;
    wire [1:0] retest_cnt;
    wire [1:0] meas_cnt;
    wire       need_retest;
    wire       done;
    wire       error_out;

    localparam [1:0] RES_NONE   = 2'b00;
    localparam [1:0] RES_PASS   = 2'b01;
    localparam [1:0] RES_RETEST = 2'b10;
    localparam [1:0] RES_FAIL   = 2'b11;

    integer pass_count;
    integer fail_count;

    spo2_difference u_diff (
        .rh_spo2    (rh_spo2),
        .foot_spo2  (foot_spo2),
        .diff_out   (diff_out),
        .rh_ge_foot (rh_ge_foot)
    );

    threshold_comparator u_cmp (
        .rh_spo2    (rh_spo2),
        .foot_spo2  (foot_spo2),
        .diff_in    (diff_out),
        .rh_lt_90   (rh_lt_90),
        .foot_lt_90 (foot_lt_90),
        .rh_lt_95   (rh_lt_95),
        .foot_lt_95 (foot_lt_95),
        .rh_ge_95   (rh_ge_95),
        .foot_ge_95 (foot_ge_95),
        .diff_gt_3  (diff_gt_3),
        .diff_le_3  (diff_le_3)
    );

    algorithm_updated #(.MAX_RETESTS(2'd1)) dut (
        .clk             (clk),
        .reset           (reset),
        .session_start   (session_start),
        .engine_en_start (engine_en_start),
        .eval_strobe     (eval_strobe),
        .retest_ready    (retest_ready),
        .sys_error       (sys_error),
        .rh_lt_90        (rh_lt_90),
        .foot_lt_90      (foot_lt_90),
        .rh_ge_95        (rh_ge_95),
        .foot_ge_95      (foot_ge_95),
        .diff_le_3       (diff_le_3),
        .diff_gt_3       (diff_gt_3),
        .result          (result),
        .state_out       (state_out),
        .retest_cnt      (retest_cnt),
        .meas_cnt        (meas_cnt),
        .need_retest     (need_retest),
        .done            (done),
        .error_out       (error_out)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task start_new_session;
        begin
            @(negedge clk);
            session_start   = 1'b1;
            engine_en_start = 1'b1;
            sys_error       = 1'b0;
            @(negedge clk);
            session_start   = 1'b0;
        end
    endtask

    task apply_measurement;
        input [6:0] r_val;
        input [6:0] f_val;
        begin
            @(negedge clk);
            rh_spo2     = r_val;
            foot_spo2   = f_val;
            eval_strobe = 1'b1;
            @(negedge clk);
            eval_strobe = 1'b0;
            @(negedge clk);
        end
    endtask

    task trigger_retest_ready;
        begin
            @(negedge clk);
            retest_ready = 1'b1;
            @(negedge clk);
            retest_ready = 1'b0;
        end
    endtask

    task check_result;
        input [255:0] label;
        input [1:0]   exp_res;
        input [1:0]   exp_rcnt;
        input [1:0]   exp_mcnt;
        begin
            if (result === exp_res && retest_cnt === exp_rcnt && meas_cnt === exp_mcnt) begin
                $display("[PASS] %0s | res=%b rcnt=%0d mcnt=%0d", label, result, retest_cnt, meas_cnt);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s | got res=%b rcnt=%0d mcnt=%0d (exp %b %0d %0d)",
                         label, result, retest_cnt, meas_cnt, exp_res, exp_rcnt, exp_mcnt);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("simulation/alg_updated.vcd");
        $dumpvars(0, tb_algorithm_updated);

        pass_count      = 0;
        fail_count      = 0;
        reset           = 1'b1;
        session_start   = 1'b0;
        engine_en_start = 1'b0;
        eval_strobe     = 1'b0;
        retest_ready    = 1'b0;
        sys_error       = 1'b0;
        rh_spo2         = 7'd0;
        foot_spo2       = 7'd0;

        repeat (2) @(negedge clk);
        reset = 1'b0;

        $display("=== Unit Test: Algorithm 2 (2025 Updated AAP) ===");

        // 1. Clear PASS (95, 98, D=3) -> Both >= 95 and D<=3
        start_new_session;
        apply_measurement(7'd95, 7'd98);
        check_result("2025 Clear PASS (95,98)", RES_PASS, 2'd0, 2'd1);

        // 2. 2025 Divergent case (94, 96, D=2) -> RETEST in 2025 (RH < 95)!
        start_new_session;
        apply_measurement(7'd94, 7'd96);
        check_result("2025 Single<95 RETEST (94,96)", RES_RETEST, 2'd0, 2'd1);
        trigger_retest_ready;
        apply_measurement(7'd96, 7'd96);
        check_result("2025 Retest 1 PASS (96,96)", RES_PASS, 2'd1, 2'd2);

        // 3. 2025 Boundary D=3 with F=92 (95, 92) -> RETEST -> Retest 1 exhausted -> FAIL
        start_new_session;
        apply_measurement(7'd95, 7'd92);
        check_result("2025 Boundary (95,92) RETEST", RES_RETEST, 2'd0, 2'd1);
        trigger_retest_ready;
        apply_measurement(7'd94, 7'd96); // Still not both >=95 -> FAIL on Retest 1!
        check_result("2025 Retest 1 Exhausted FAIL", RES_FAIL, 2'd1, 2'd2);

        // 4. Immediate FAIL (98, 89)
        start_new_session;
        apply_measurement(7'd98, 7'd89);
        check_result("2025 Immediate FAIL (98,89)", RES_FAIL, 2'd0, 2'd1);

        $display("=== Algorithm 2 Unit Summary: %0d PASSED, %0d FAILED ===", pass_count, fail_count);
        if (fail_count != 0) $display("RESULT: UNIT_TEST_FAILED");
        else $display("RESULT: ALL_TESTS_PASSED");
        $finish;
    end

endmodule
