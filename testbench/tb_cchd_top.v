// =============================================================================
// Testbench: tb_cchd_top
// Description:
//   Comprehensive system-level verification of cchd_top covering ALL 6
//   required test categories (A through F):
//     Cat A: Clear PASS cases (98/97, 96/96, 95/98)
//     Cat B: Immediate FAIL cases (89/98, 98/89, 85/86)
//     Cat C: RETEST & Combinational Divergence cases (94/96, 96/92, 95/91)
//     Cat D: Exact Boundary cases (90%, 94%, 95%, D=3%, D=4%)
//     Cat E: Repeated measurements & Sequential Divergence (retest counters)
//     Cat F: Invalid inputs (>100), missing SAMPLE_VALID, mid-screen RESET, MODE
//
// Standard: Verilog-2001
// =============================================================================
`timescale 1ns / 1ps

module tb_cchd_top;

    localparam WAIT_CYCLES_SIM = 6; // Short simulation timer representing 1-hr wait

    reg        CLK;
    reg        RESET;
    reg        START;
    reg        SAMPLE_VALID;
    reg  [6:0] RH_SPO2;
    reg  [6:0] FOOT_SPO2;
    reg  [1:0] MODE;

    wire [1:0] ALG1_RESULT;
    wire [1:0] ALG2_RESULT;
    wire [3:0] ALG1_STATE;
    wire [3:0] ALG2_STATE;
    wire [1:0] ALG1_RETEST_CNT;
    wire [1:0] ALG2_RETEST_CNT;
    wire [1:0] ALG1_MEAS_CNT;
    wire [1:0] ALG2_MEAS_CNT;

    wire [6:0] SPO2_DIFF;
    wire       COMP_VALID;
    wire       BOTH_PASS;
    wire       BOTH_FAIL;
    wire       BOTH_RETEST;
    wire       OUTCOME_DIFF;

    wire       ERROR_FLAG;
    wire       WAITING_RETEST;
    wire       READY_FOR_SAMPLE;
    wire       SESSION_DONE;
    wire [2:0] SYS_STAGE;
    wire [2:0] LED_ALG1;
    wire [2:0] LED_ALG2;
    wire [6:0] DIFF_SEG_TENS;
    wire [6:0] DIFF_SEG_ONES;

    localparam [1:0] RES_NONE   = 2'b00;
    localparam [1:0] RES_PASS   = 2'b01;
    localparam [1:0] RES_RETEST = 2'b10;
    localparam [1:0] RES_FAIL   = 2'b11;

    localparam [1:0] MODE_DUAL  = 2'b00;
    localparam [1:0] MODE_ALG1  = 2'b01;
    localparam [1:0] MODE_ALG2  = 2'b10;

    integer pass_cnt;
    integer fail_cnt;

    cchd_top #(
        .WAIT_CYCLES   (WAIT_CYCLES_SIM),
        .COUNTER_WIDTH (8)
    ) dut (
        .CLK              (CLK),
        .RESET            (RESET),
        .START            (START),
        .SAMPLE_VALID     (SAMPLE_VALID),
        .RH_SPO2          (RH_SPO2),
        .FOOT_SPO2        (FOOT_SPO2),
        .MODE             (MODE),
        .ALG1_RESULT      (ALG1_RESULT),
        .ALG2_RESULT      (ALG2_RESULT),
        .ALG1_STATE       (ALG1_STATE),
        .ALG2_STATE       (ALG2_STATE),
        .ALG1_RETEST_CNT  (ALG1_RETEST_CNT),
        .ALG2_RETEST_CNT  (ALG2_RETEST_CNT),
        .ALG1_MEAS_CNT    (ALG1_MEAS_CNT),
        .ALG2_MEAS_CNT    (ALG2_MEAS_CNT),
        .SPO2_DIFF        (SPO2_DIFF),
        .COMP_VALID       (COMP_VALID),
        .BOTH_PASS        (BOTH_PASS),
        .BOTH_FAIL        (BOTH_FAIL),
        .BOTH_RETEST      (BOTH_RETEST),
        .OUTCOME_DIFF     (OUTCOME_DIFF),
        .ERROR_FLAG       (ERROR_FLAG),
        .WAITING_RETEST   (WAITING_RETEST),
        .READY_FOR_SAMPLE (READY_FOR_SAMPLE),
        .SESSION_DONE     (SESSION_DONE),
        .SYS_STAGE        (SYS_STAGE),
        .LED_ALG1         (LED_ALG1),
        .LED_ALG2         (LED_ALG2),
        .DIFF_SEG_TENS    (DIFF_SEG_TENS),
        .DIFF_SEG_ONES    (DIFF_SEG_ONES)
    );

    initial CLK = 1'b0;
    always #5 CLK = ~CLK;

    // Helper: hard synchronous reset
    task do_reset;
        begin
            @(negedge CLK);
            RESET        = 1'b1;
            START        = 1'b0;
            SAMPLE_VALID = 1'b0;
            RH_SPO2      = 7'd0;
            FOOT_SPO2    = 7'd0;
            MODE         = MODE_DUAL;
            repeat (2) @(negedge CLK);
            RESET = 1'b0;
        end
    endtask

    // Helper: start a new session in given mode
    task start_session;
        input [1:0] m;
        begin
            @(negedge CLK);
            MODE  = m;
            START = 1'b1;
            @(negedge CLK);
            START = 1'b0;
        end
    endtask

    // Helper: wait until READY_FOR_SAMPLE, then feed one sample and wait for evaluation
    task feed_sample;
        input [6:0] r;
        input [6:0] f;
        integer guard;
        begin
            guard = 0;
            while (!READY_FOR_SAMPLE && guard < 50) begin
                @(negedge CLK);
                guard = guard + 1;
            end
            RH_SPO2      = r;
            FOOT_SPO2    = f;
            SAMPLE_VALID = 1'b1;
            @(negedge CLK);
            SAMPLE_VALID = 1'b0;
            // Wait 3 cycles: CAPTURE_WAIT -> EVAL -> CHECK -> DONE/WAIT_TIMER/ERROR
            repeat (3) @(negedge CLK);
        end
    endtask

    // Helper: assert dual-mode outcomes & comparison flags
    task verify_dual;
        input [319:0] name;
        input [1:0]   exp_a1;
        input [1:0]   exp_a2;
        input [6:0]   exp_diff;
        input         exp_bp;
        input         exp_bf;
        input         exp_br;
        input         exp_od;
        begin
            if (ALG1_RESULT === exp_a1 && ALG2_RESULT === exp_a2 &&
                SPO2_DIFF === exp_diff &&
                BOTH_PASS === exp_bp && BOTH_FAIL === exp_bf &&
                BOTH_RETEST === exp_br && OUTCOME_DIFF === exp_od) begin
                $display("[PASS] %0s | A1=%b A2=%b D=%0d | BP=%b BF=%b BR=%b DIFF=%b | R1=%0d R2=%0d",
                         name, ALG1_RESULT, ALG2_RESULT, SPO2_DIFF,
                         BOTH_PASS, BOTH_FAIL, BOTH_RETEST, OUTCOME_DIFF,
                         ALG1_RETEST_CNT, ALG2_RETEST_CNT);
                pass_cnt = pass_cnt + 1;
            end else begin
                $display("[FAIL] %0s | GOT A1=%b A2=%b D=%0d BP=%b BF=%b BR=%b DIFF=%b | EXP A1=%b A2=%b D=%0d BP=%b BF=%b BR=%b DIFF=%b",
                         name, ALG1_RESULT, ALG2_RESULT, SPO2_DIFF,
                         BOTH_PASS, BOTH_FAIL, BOTH_RETEST, OUTCOME_DIFF,
                         exp_a1, exp_a2, exp_diff, exp_bp, exp_bf, exp_br, exp_od);
                fail_cnt = fail_cnt + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("simulation/cchd_top.vcd");
        $dumpvars(0, tb_cchd_top);

        pass_cnt = 0;
        fail_cnt = 0;

        do_reset;
        $display("======================================================================");
        $display("  DUAL-ALGORITHM CCHD SCREENING ENGINE — FULL VERIFICATION SUITE");
        $display("======================================================================");

        // ---------------------------------------------------------------------
        // CATEGORY A: Clear PASS Cases
        // ---------------------------------------------------------------------
        $display("\n--- Category A: Clear PASS Cases ---");
        start_session(MODE_DUAL);
        feed_sample(7'd98, 7'd97);
        verify_dual("CatA-1: RH=98 FOOT=97", RES_PASS, RES_PASS, 7'd1, 1'b1, 1'b0, 1'b0, 1'b0);

        start_session(MODE_DUAL);
        feed_sample(7'd96, 7'd96);
        verify_dual("CatA-2: RH=96 FOOT=96", RES_PASS, RES_PASS, 7'd0, 1'b1, 1'b0, 1'b0, 1'b0);

        start_session(MODE_DUAL);
        feed_sample(7'd95, 7'd98);
        verify_dual("CatA-3: RH=95 FOOT=98", RES_PASS, RES_PASS, 7'd3, 1'b1, 1'b0, 1'b0, 1'b0);

        // ---------------------------------------------------------------------
        // CATEGORY B: Immediate FAIL Cases
        // ---------------------------------------------------------------------
        $display("\n--- Category B: Immediate FAIL Cases ---");
        start_session(MODE_DUAL);
        feed_sample(7'd89, 7'd98);
        verify_dual("CatB-1: RH=89 FOOT=98", RES_FAIL, RES_FAIL, 7'd9, 1'b0, 1'b1, 1'b0, 1'b0);

        start_session(MODE_DUAL);
        feed_sample(7'd98, 7'd89);
        verify_dual("CatB-2: RH=98 FOOT=89", RES_FAIL, RES_FAIL, 7'd9, 1'b0, 1'b1, 1'b0, 1'b0);

        start_session(MODE_DUAL);
        feed_sample(7'd85, 7'd86);
        verify_dual("CatB-3: RH=85 FOOT=86", RES_FAIL, RES_FAIL, 7'd1, 1'b0, 1'b1, 1'b0, 1'b0);

        // ---------------------------------------------------------------------
        // CATEGORY C: RETEST & Combinational Divergence Cases
        // ---------------------------------------------------------------------
        $display("\n--- Category C: RETEST & Combinational Divergence Cases ---");
        // RH=94, FOOT=96 (D=2): 2011=PASS (FOOT>=95 & D<=3), 2025=RETEST (RH<95) -> DIVERGE!
        start_session(MODE_DUAL);
        feed_sample(7'd94, 7'd96);
        verify_dual("CatC-1a: RH=94 FOOT=96 (DIVERGE)", RES_PASS, RES_RETEST, 7'd2, 1'b0, 1'b0, 1'b0, 1'b1);
        // Complete Retest 1 for Alg 2 with 96/96 while Alg 1 stays locked in PASS
        feed_sample(7'd96, 7'd96);
        verify_dual("CatC-1b: Retest1 96/96 (A1 locked PASS, A2->PASS)", RES_PASS, RES_PASS, 7'd0, 1'b1, 1'b0, 1'b0, 1'b0);

        // RH=96, FOOT=92 (D=4): Both RETEST
        start_session(MODE_DUAL);
        feed_sample(7'd96, 7'd92);
        verify_dual("CatC-2: RH=96 FOOT=92 (D=4)", RES_RETEST, RES_RETEST, 7'd4, 1'b0, 1'b0, 1'b1, 1'b0);
        do_reset;

        // RH=95, FOOT=91 (D=4): Both RETEST
        start_session(MODE_DUAL);
        feed_sample(7'd95, 7'd91);
        verify_dual("CatC-3: RH=95 FOOT=91 (D=4)", RES_RETEST, RES_RETEST, 7'd4, 1'b0, 1'b0, 1'b1, 1'b0);
        do_reset;

        // ---------------------------------------------------------------------
        // CATEGORY D: Exact Boundary Cases
        // ---------------------------------------------------------------------
        $display("\n--- Category D: Boundary Cases (90%%, 94%%, 95%%, D=3%%, D=4%%) ---");
        start_session(MODE_DUAL);
        feed_sample(7'd90, 7'd90);
        verify_dual("CatD-1: Exact 90% (90,90)", RES_RETEST, RES_RETEST, 7'd0, 1'b0, 1'b0, 1'b1, 1'b0);
        do_reset;

        start_session(MODE_DUAL);
        feed_sample(7'd94, 7'd94);
        verify_dual("CatD-2: Exact 94% (94,94)", RES_RETEST, RES_RETEST, 7'd0, 1'b0, 1'b0, 1'b1, 1'b0);
        do_reset;

        start_session(MODE_DUAL);
        feed_sample(7'd95, 7'd95);
        verify_dual("CatD-3: Exact 95% (95,95)", RES_PASS, RES_PASS, 7'd0, 1'b1, 1'b0, 1'b0, 1'b0);

        start_session(MODE_DUAL);
        feed_sample(7'd98, 7'd95);
        verify_dual("CatD-4: Exact D=3% Both>=95 (98,95)", RES_PASS, RES_PASS, 7'd3, 1'b1, 1'b0, 1'b0, 1'b0);

        start_session(MODE_DUAL);
        feed_sample(7'd95, 7'd92);
        verify_dual("CatD-5: Exact D=3% One<95 (95,92 DIVERGE)", RES_PASS, RES_RETEST, 7'd3, 1'b0, 1'b0, 1'b0, 1'b1);
        do_reset;

        start_session(MODE_DUAL);
        feed_sample(7'd99, 7'd95);
        verify_dual("CatD-6: Exact D=4% Both>=95 (99,95)", RES_RETEST, RES_RETEST, 7'd4, 1'b0, 1'b0, 1'b1, 1'b0);
        do_reset;

        // ---------------------------------------------------------------------
        // CATEGORY E: Repeated Measurements & Sequential Divergence
        // ---------------------------------------------------------------------
        $display("\n--- Category E: Repeated Measurements & Sequential Divergence ---");
        // E1: Initial RETEST -> Retest 1 PASS
        start_session(MODE_DUAL);
        feed_sample(7'd93, 7'd93);
        verify_dual("CatE-1a: Init 93/93 -> Both RETEST", RES_RETEST, RES_RETEST, 7'd0, 1'b0, 1'b0, 1'b1, 1'b0);
        feed_sample(7'd96, 7'd97);
        verify_dual("CatE-1b: Retest1 96/97 -> Both PASS", RES_PASS, RES_PASS, 7'd1, 1'b1, 1'b0, 1'b0, 1'b0);

        // E2: Initial RETEST -> Retest 1 Immediate FAIL (<90)
        start_session(MODE_DUAL);
        feed_sample(7'd93, 7'd93);
        verify_dual("CatE-2a: Init 93/93 -> Both RETEST", RES_RETEST, RES_RETEST, 7'd0, 1'b0, 1'b0, 1'b1, 1'b0);
        feed_sample(7'd88, 7'd95);
        verify_dual("CatE-2b: Retest1 88/95 -> Both FAIL", RES_FAIL, RES_FAIL, 7'd7, 1'b0, 1'b1, 1'b0, 1'b0);

        // E3: SEQUENTIAL DIVERGENCE — Retest 1 exhausts Alg 2 (FAIL), Alg 1 continues to Retest 2 (PASS)!
        start_session(MODE_DUAL);
        feed_sample(7'd93, 7'd93);
        verify_dual("CatE-3a: Init 93/93 -> Both RETEST", RES_RETEST, RES_RETEST, 7'd0, 1'b0, 1'b0, 1'b1, 1'b0);
        feed_sample(7'd92, 7'd92);
        verify_dual("CatE-3b: Retest1 92/92 -> A1=RETEST, A2=FAIL (SEQ DIVERGE)", RES_RETEST, RES_FAIL, 7'd0, 1'b0, 1'b0, 1'b0, 1'b1);
        feed_sample(7'd96, 7'd96);
        verify_dual("CatE-3c: Retest2 96/96 -> A1=PASS, A2=FAIL (FINAL DIVERGE)", RES_PASS, RES_FAIL, 7'd0, 1'b0, 1'b0, 1'b0, 1'b1);

        // E4: All permitted retests exhausted for BOTH algorithms -> Both FAIL
        start_session(MODE_DUAL);
        feed_sample(7'd93, 7'd93);
        feed_sample(7'd92, 7'd92);
        feed_sample(7'd91, 7'd91);
        verify_dual("CatE-4: All Retests Exhausted (93->92->91) -> Both FAIL", RES_FAIL, RES_FAIL, 7'd0, 1'b0, 1'b1, 1'b0, 1'b0);

        // ---------------------------------------------------------------------
        // CATEGORY F: Invalid Inputs, Missing SAMPLE_VALID, Mid-Screen RESET, MODE
        // ---------------------------------------------------------------------
        $display("\n--- Category F: Invalid Inputs, Reset, Missing Valid, Mode ---");
        // F1: RH > 100 (101, 96) -> ERROR_FLAG=1, LEDs off
        start_session(MODE_DUAL);
        feed_sample(7'd101, 7'd96);
        if (ERROR_FLAG === 1'b1 && LED_ALG1 === 3'b000 && LED_ALG2 === 3'b000 && COMP_VALID === 1'b0) begin
            $display("[PASS] CatF-1: Invalid RH=101 detected | ERROR_FLAG=1 LEDs=000");
            pass_cnt = pass_cnt + 1;
        end else begin
            $display("[FAIL] CatF-1: Invalid RH=101 not handled properly");
            fail_cnt = fail_cnt + 1;
        end

        // F2: FOOT > 100 (96, 127) -> ERROR_FLAG=1
        start_session(MODE_DUAL);
        feed_sample(7'd96, 7'd127);
        if (ERROR_FLAG === 1'b1 && LED_ALG1 === 3'b000 && LED_ALG2 === 3'b000) begin
            $display("[PASS] CatF-2: Invalid FOOT=127 detected | ERROR_FLAG=1");
            pass_cnt = pass_cnt + 1;
        end else begin
            $display("[FAIL] CatF-2: Invalid FOOT=127 not handled properly");
            fail_cnt = fail_cnt + 1;
        end

        // F3: Missing SAMPLE_VALID (held low for 5 cycles) -> stays in READY_FOR_SAMPLE
        start_session(MODE_DUAL);
        RH_SPO2      = 7'd98;
        FOOT_SPO2    = 7'd97;
        SAMPLE_VALID = 1'b0;
        repeat (5) @(negedge CLK);
        if (READY_FOR_SAMPLE === 1'b1 && ALG1_RESULT === RES_NONE && ALG2_RESULT === RES_NONE) begin
            $display("[PASS] CatF-3: Missing SAMPLE_VALID ignored safely | READY_FOR_SAMPLE=1");
            pass_cnt = pass_cnt + 1;
        end else begin
            $display("[FAIL] CatF-3: Unintended transition without SAMPLE_VALID");
            fail_cnt = fail_cnt + 1;
        end

        // F4: Mid-screening RESET during WAITING_RETEST
        feed_sample(7'd93, 7'd93); // Now waiting on retest timer
        @(negedge CLK);
        RESET = 1'b1;
        @(negedge CLK);
        RESET = 1'b0;
        if (SYS_STAGE === 3'd0 && ALG1_RESULT === RES_NONE && ALG2_RESULT === RES_NONE &&
            ALG1_RETEST_CNT === 2'd0 && ALG2_RETEST_CNT === 2'd0) begin
            $display("[PASS] CatF-4: Mid-screening RESET cleared FSMs & counters cleanly");
            pass_cnt = pass_cnt + 1;
        end else begin
            $display("[FAIL] CatF-4: Mid-screening RESET failed to clear state");
            fail_cnt = fail_cnt + 1;
        end

        // F5: Single-Algorithm MODE_ALG1 (2'b01)
        start_session(MODE_ALG1);
        feed_sample(7'd94, 7'd96);
        if (ALG1_RESULT === RES_PASS && ALG2_RESULT === RES_NONE && COMP_VALID === 1'b0 && SESSION_DONE === 1'b1) begin
            $display("[PASS] CatF-5: MODE_ALG1 isolated Alg1=PASS, Alg2=IDLE, COMP_VALID=0");
            pass_cnt = pass_cnt + 1;
        end else begin
            $display("[FAIL] CatF-5: MODE_ALG1 isolation failed | A1=%b A2=%b DONE=%b", ALG1_RESULT, ALG2_RESULT, SESSION_DONE);
            fail_cnt = fail_cnt + 1;
        end

        // F6: Single-Algorithm MODE_ALG2 (2'b10)
        start_session(MODE_ALG2);
        feed_sample(7'd98, 7'd97);
        if (ALG1_RESULT === RES_NONE && ALG2_RESULT === RES_PASS && COMP_VALID === 1'b0 && SESSION_DONE === 1'b1) begin
            $display("[PASS] CatF-6: MODE_ALG2 isolated Alg1=IDLE, Alg2=PASS, COMP_VALID=0");
            pass_cnt = pass_cnt + 1;
        end else begin
            $display("[FAIL] CatF-6: MODE_ALG2 isolation failed | A1=%b A2=%b DONE=%b", ALG1_RESULT, ALG2_RESULT, SESSION_DONE);
            fail_cnt = fail_cnt + 1;
        end

        $display("\n======================================================================");
        $display("  TOP-LEVEL VERIFICATION SUMMARY: %0d PASSED, %0d FAILED", pass_cnt, fail_cnt);
        $display("======================================================================");

        if (fail_cnt != 0) $display("RESULT: TOP_TEST_FAILED");
        else $display("RESULT: ALL_TESTS_PASSED");
        $finish;
    end

endmodule
