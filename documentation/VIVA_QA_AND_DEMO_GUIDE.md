# Viva Voce Questions & Answers + Demonstration Guide

## Dual-Algorithm Critical Congenital Heart Disease (CCHD) Pulse-Oximetry Screening Engine

---

## Part 1: Live Simulation Demonstration Guide (AMD Vivado 2026.1)

### Quick One-Command Verification
From the project root (`ADDC_PBL/`), run:
```powershell
powershell -ExecutionPolicy Bypass -File simulation/run_vivado_sim.ps1
```
This compiles all 10 Verilog-2001 RTL modules and 3 testbenches using `xvlog`, elaborates with `xelab`, runs `xsim`, prints all **46/46 PASS** checks, and saves VCD waveforms in `simulation/`.

### Opening Waveforms in Vivado GUI
1. Launch **AMD Vivado 2026.1** → **Flow** → **Open Static Simulation** (or open `simulation/cchd_top.vcd` via GTKWave / Vivado TCL).
2. Key signals to highlight for examiners:
   - `RH_SPO2`, `FOOT_SPO2`, `SPO2_DIFF` (unsigned decimal)
   - `ALG1_STATE`, `ALG1_RESULT`, `ALG1_RETEST_CNT` (2011 AAP Engine)
   - `ALG2_STATE`, `ALG2_RESULT`, `ALG2_RETEST_CNT` (2025 AAP Engine)
   - `OUTCOME_DIFF`, `BOTH_PASS`, `BOTH_FAIL`, `BOTH_RETEST`, `ERROR_FLAG`, `WAITING_RETEST`
3. Highlight the **two divergence windows** during your demo:
   - **Combinational Divergence (`CatC-1a`, `RH=94, FOOT=96`):** Show `ALG1_RESULT = 01 (PASS)` while `ALG2_RESULT = 10 (RETEST)` and `OUTCOME_DIFF = 1`.
   - **Sequential Divergence (`CatE-3b/3c`, `93/93 → 92/92 → 96/96`):** Show Algorithm 2 locking into `11 (FAIL)` after 1 retest while Algorithm 1 continues to Retest 2 and reaches `01 (PASS)`.

---

## Part 2: Viva Voce Questions & Model Answers (ADDC Focus)

### Q1. What is the core difference between the 2011 AAP and 2025 AAP CCHD screening algorithms, and how does that change the digital circuit?
**Answer:** There are two exact differences:
1. **Combinational PASS rule:** The 2011 AAP algorithm (Kemper et al.) passes if **either** the right hand OR foot is $\ge 95\%$ (with $|R - F| \le 3\%$), which synthesizes to an **OR gate** (`rh_ge_95 | foot_ge_95`). The updated 2025 AAP algorithm (Oster et al.) requires **both** sites to be $\ge 95\%$, which synthesizes to an **AND gate** (`rh_ge_95 & foot_ge_95`).
2. **Sequential Retest Limit:** The 2011 algorithm permits up to **2 retests** (3 total measurements), whereas the 2025 algorithm permits **only 1 retest** (2 total measurements). In hardware, this is reflected in independent 2-bit retest counters with distinct terminal-count parameters (`MAX_RETESTS = 2` vs `MAX_RETESTS = 1`).

### Q2. Why did you choose a 7-bit unsigned representation for SpO₂, and how do you reject invalid inputs ($> 100$)?
**Answer:** Oxygen saturation ranges from $0\%$ to $100\%$. Since $2^6 - 1 = 63 < 100 < 127 = 2^7 - 1$, **7 bits** is the minimum unsigned binary width. Values $101\text{--}127$ are invalid. Because $100_{10} = \text{7'b110\_0100}$, we derived the minimized gate-level Boolean equation $X_{>100} = b_6 b_5 (b_4 + b_3 + b_2(b_1 + b_0))$. When asserted during capture, `input_interface` blocks loading the invalid data into the SpO₂ registers and sets `input_error`, moving active FSMs to `ERROR`.

### Q3. How does your Absolute Difference Calculator compute $|R - F|$ without signed overflow?
**Answer:** `spo2_difference` uses two 7-bit unsigned two's-complement subtractors in parallel: `{c_rf, diff_rf} = {1'b0, R} + {1'b0, ~F} + 1` and `diff_fr = F + ~R + 1`. The 8th-bit carry-out `c_rf` equals `1` if and only if $R \ge F$ (no borrow). A 7-bit 2:1 multiplexer controlled by `c_rf` selects `diff_rf` when $R \ge F$ and `diff_fr` otherwise. Because $0 \le R, F \le 100$, the result is strictly in $[0, 100]$ with zero overflow.

### Q4. Explain how you minimized the threshold comparators for $90\%$, $95\%$, and $3\%$.
**Answer:** Because the thresholds are fixed constants ($90 = \text{101\_1010}_2$, $95 = \text{101\_1111}_2$, $3 = \text{000\_0011}_2$), full 7-bit general comparators simplify to small gate networks:
- $X \ge 95 = b_6(b_5 + b_4 b_3 b_2 b_1 b_0)$
- $X \ge 90 = b_6(b_5 + b_4 b_3(b_2 + b_1))$
- $D > 3 = d_6 + d_5 + d_4 + d_3 + d_2$ (a single 5-input OR gate!)

### Q5. Are your algorithm FSMs Moore or Mealy machines, and why?
**Answer:** Both `algorithm_2011` and `algorithm_updated` are **Moore FSMs** for all outputs (`result`, `need_retest`, `done`, `error_out`). Every output is decoded strictly from the registered `state` flip-flops, guaranteeing glitch-free transitions on downstream LEDs and the comparison unit.

### Q6. What happens if Algorithm 1 passes on the first reading (`RH=94, FOOT=96`) while Algorithm 2 requires a retest?
**Answer:** `algorithm_2011` enters its terminal state `SCREEN_PASS` and **locks** its result (`PASS`, `retest_cnt = 0`), ignoring subsequent retest strobes. Meanwhile, `control_unit` detects `alg2_need_retest == 1`, runs `timer_counter`, and accepts Retest 1 solely for `algorithm_updated`. Once Algorithm 2 reaches `SCREEN_PASS` or `SCREEN_FAIL`, `all_done` becomes `1` and `SESSION_DONE` asserts.

### Q7. How is the clinical 1-hour retest interval handled in hardware simulation?
**Answer:** Via a parameterized `timer_counter` module (`WAIT_CYCLES`). In simulation we set `WAIT_CYCLES = 6` cycles so waveforms are fast and readable; on a 100 MHz FPGA clock, scaling `WAIT_CYCLES` to $3.6 \times 10^{11}$ (39-bit counter) realizes an exact 1-hour hardware interval without changing any FSM logic.

### Q8. How did you prevent latch inference and race conditions in Verilog-2001?
**Answer:** Every combinational `always @(*)` block assigns default values to all outputs at the top and includes a `default:` branch in every `case` statement. All sequential `always @(posedge clk)` blocks use non-blocking (`<=`) assignments and synchronous active-high `reset`.

### Q9. Can this circuit be used clinically on newborns?
**Answer:** **No.** It is strictly an academic digital circuit demonstration for ADDC. Clinical deployment would require medical-grade pulse-oximetry front-end sensors, motion-artifact filtering, regulatory approval (FDA/CDSCO), and clinical validation.
