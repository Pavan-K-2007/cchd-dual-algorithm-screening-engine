# Phase 2: Digital System Architecture

## Dual-Algorithm Critical Congenital Heart Disease (CCHD) Pulse-Oximetry Screening Engine

> **Academic Disclaimer:** This architecture is designed for an undergraduate **Analysis and Design of Digital Circuits (ADDC)** hardware design and simulation project. It is **not** a clinically validated medical device.

---

## 1. Architectural Design Philosophy

The system is partitioned using a classic **Datapath + Control Path** hardware architecture:

- **Shared Front-End Datapath (Modules A, B, C):** Captures, range-validates, and registers the 7-bit unsigned SpO₂ readings, computes the unsigned absolute difference $D = |R - F|$, and generates parallel single-bit threshold comparator flags (`<90`, `<95`, `≥95`, `>3`, `≤3`).
- **Two Completely Independent Screening Engines (Modules D & E):** Algorithm 1 (2011 AAP) and Algorithm 2 (2025 AAP) each contain their own **dedicated combinational decision logic**, **independent FSM state register**, **independent retest & measurement counters**, and **independent output registers**. Neither engine shares decision gates or state memory with the other.
- **Centralized Session & Timing Coordinator (Module F + Timer):** Coordinates `START`, `RESET`, `MODE`, `SAMPLE_VALID` capture strobes, invalid-input fault handling, and the parameterized retest-interval timer (`timer_counter`). Crucially, if one engine reaches a terminal state (`PASS` or `FAIL`) while the other still requires a retest, the finished engine locks its result while the coordinator continues servicing retests for the active engine.
- **Back-End Comparison & Output Decoding (Modules G & H):** Pure combinational comparison of both registered engine decisions plus LED / 7-segment output decoding.

---

## 2. Top-Level System Block Diagram

```mermaid
flowchart LR
    subgraph EXT["External Inputs"]
        IN_SPO2["RH_SPO2[6:0]\nFOOT_SPO2[6:0]"]
        IN_CTRL["CLK, RESET, START\nSAMPLE_VALID, MODE[1:0]"]
    end

    subgraph FRONT["Front-End Datapath"]
        MOD_A["Module A\ninput_interface\n(Range Check + 7-bit Regs)"]
        MOD_B["Module B\nspo2_difference\n(DIFF = |RH - FOOT|)"]
        MOD_C["Module C\nthreshold_comparator\n(<90, <95, >=95, >3, <=3)"]
    end

    subgraph CTRL["Control & Timing"]
        MOD_F["Module F\ncontrol_unit\n(Session & Capture FSM)"]
        TMR["timer_counter\n(Parameterized 1-hr\nSim Wait Timer)"]
    end

    subgraph ENGINES["Independent Screening Engines"]
        MOD_D["Module D\nalgorithm_2011\n(2011 Decision + FSM +\nRetest Cnt Max=2)"]
        MOD_E["Module E\nalgorithm_updated\n(2025 Decision + FSM +\nRetest Cnt Max=1)"]
    end

    subgraph BACK["Comparison & Output"]
        MOD_G["Module G\ncomparison_unit\n(Match / Divergence Logic)"]
        MOD_H["Module H\noutput_decoder\n(LEDs + 7-Seg + Status)"]
    end

    IN_SPO2 --> MOD_A
    IN_CTRL --> MOD_F
    MOD_F -->|"capture_en, clear_err"| MOD_A
    MOD_A -->|"input_error, data_ready"| MOD_F
    MOD_A -->|"rh_reg[6:0], foot_reg[6:0]"| MOD_B
    MOD_A -->|"rh_reg[6:0], foot_reg[6:0]"| MOD_C
    MOD_B -->|"diff_out[6:0]"| MOD_C
    MOD_B -->|"diff_out[6:0]"| MOD_H

    MOD_F <-->|"timer_start, timer_done"| TMR

    MOD_C -->|"Threshold Flags (8 bits)"| MOD_D
    MOD_C -->|"Threshold Flags (8 bits)"| MOD_E

    MOD_F -->|"alg1_en, eval_strobe, timer_done, sys_error"| MOD_D
    MOD_F -->|"alg2_en, eval_strobe, timer_done, sys_error"| MOD_E

    MOD_D -->|"alg1_need_retest, alg1_done"| MOD_F
    MOD_E -->|"alg2_need_retest, alg2_done"| MOD_F

    MOD_D -->|"alg1_result[1:0], alg1_err"| MOD_G
    MOD_E -->|"alg2_result[1:0], alg2_err"| MOD_G
    MOD_F -->|"mode_reg[1:0]"| MOD_G

    MOD_D -->|"alg1_result, state, meas_cnt, retest_cnt"| MOD_H
    MOD_E -->|"alg2_result, state, meas_cnt, retest_cnt"| MOD_H
    MOD_G -->|"both_pass, both_fail, both_retest, outcome_diff"| MOD_H
    MOD_F -->|"sys_stage[2:0]"| MOD_H
```

---

## 3. Top-Level Signal & Port Specification (`cchd_top`)

### 3.1 Primary System Inputs

| Signal | Width | Direction | Active Level | Description |
|---|---|---|---|---|
| `CLK` | 1 | Input | Pos-edge | System clock driving all synchronous flip-flops |
| `RESET` | 1 | Input | Active-High (Sync) | Resets all FSMs, registers, counters, and timers to `IDLE` / `0` |
| `START` | 1 | Input | Active-High | Starts a new screening session from `IDLE` (or restarts after completion/error) |
| `SAMPLE_VALID` | 1 | Input | Active-High | Indicates `RH_SPO2` and `FOOT_SPO2` are valid and ready for capture |
| `RH_SPO2` | 7 | Input | Unsigned Binary | Preductal right-hand SpO₂ (`7'd0`–`7'd100` valid; `7'd101`–`7'd127` invalid) |
| `FOOT_SPO2` | 7 | Input | Unsigned Binary | Postductal foot SpO₂ (`7'd0`–`7'd100` valid; `7'd101`–`7'd127` invalid) |
| `MODE` | 2 | Input | Encoded | `2'b00`: Dual Mode, `2'b01`: Alg 1 Only, `2'b10`: Alg 2 Only, `2'b11`: Dual Mode (safe default) |

### 3.2 Primary System Outputs

| Signal | Width | Direction | Encoding / Description |
|---|---|---|---|
| `ALG1_RESULT` | 2 | Output | `2'b00`=NONE, `2'b01`=PASS, `2'b10`=RETEST, `2'b11`=FAIL |
| `ALG2_RESULT` | 2 | Output | `2'b00`=NONE, `2'b01`=PASS, `2'b10`=RETEST, `2'b11`=FAIL |
| `ALG1_STATE` | 4 | Output | Current FSM state of Algorithm 1 (2011) engine |
| `ALG2_STATE` | 4 | Output | Current FSM state of Algorithm 2 (2025) engine |
| `ALG1_RETEST_CNT` | 2 | Output | Number of retests performed by Algorithm 1 (`0`–`2`) |
| `ALG2_RETEST_CNT` | 2 | Output | Number of retests performed by Algorithm 2 (`0`–`1`) |
| `ALG1_MEAS_CNT` | 2 | Output | Total measurements evaluated by Algorithm 1 (`0`–`3`) |
| `ALG2_MEAS_CNT` | 2 | Output | Total measurements evaluated by Algorithm 2 (`0`–`2`) |
| `SPO2_DIFF` | 7 | Output | Registered/computed absolute difference $D = \|R - F\|$ (`0`–`100`) |
| `BOTH_PASS` | 1 | Output | `1` when Dual Mode and both engines output `PASS` |
| `BOTH_FAIL` | 1 | Output | `1` when Dual Mode and both engines output `FAIL` |
| `BOTH_RETEST` | 1 | Output | `1` when Dual Mode and both engines output `RETEST` |
| `OUTCOME_DIFF` | 1 | Output | `1` when Dual Mode and both engines have active results that disagree |
| `ERROR_FLAG` | 1 | Output | `1` when an invalid SpO₂ input (`>100`) is detected |
| `WAITING_RETEST` | 1 | Output | `1` while the parameterized retest timer is counting down |
| `READY_FOR_SAMPLE` | 1 | Output | `1` when the engine is waiting for the next `SAMPLE_VALID` measurement |
| `SESSION_DONE` | 1 | Output | `1` when all enabled engines have reached a terminal state (`PASS`/`FAIL`) |
| `SYS_STAGE` | 3 | Output | High-level screening stage code for status display |
| `LED_ALG1` | 3 | Output | Decoded LEDs for Alg 1: `{FAIL_LED, RETEST_LED, PASS_LED}` |
| `LED_ALG2` | 3 | Output | Decoded LEDs for Alg 2: `{FAIL_LED, RETEST_LED, PASS_LED}` |
| `DIFF_SEG_TENS` | 7 | Output | 7-segment cathode pattern (active-low) for tens digit of `SPO2_DIFF` |
| `DIFF_SEG_ONES` | 7 | Output | 7-segment cathode pattern (active-low) for ones digit of `SPO2_DIFF` |

---

## 4. Detailed Module-by-Module Hardware Architecture

### Module A: `input_interface.v` (Input Capture & Range Validator)
- **Type:** Hybrid (Combinational range comparator + Sequential D-FF registers).
- **Inputs:** `clk`, `reset`, `capture_en`, `clear_error`, `rh_spo2_in[6:0]`, `foot_spo2_in[6:0]`.
- **Outputs:** `rh_spo2_reg[6:0]`, `foot_spo2_reg[6:0]`, `input_error`, `sample_captured`.
- **Internal Hardware:**
  - Two 7-bit combinational magnitude comparators: `rh_gt_100 = (rh_spo2_in > 7'd100)` and `foot_gt_100 = (foot_spo2_in > 7'd100)`.
  - OR gate: `invalid_comb = rh_gt_100 | foot_gt_100`.
  - Two 7-bit synchronous D-FF registers (`rh_spo2_reg`, `foot_spo2_reg`) updated **only** when `capture_en && !invalid_comb`.
  - 1-bit `input_error` register set when `capture_en && invalid_comb`, cleared on `reset` or `clear_error`.
  - 1-bit `sample_captured` single-cycle pulse register asserted when `capture_en && !invalid_comb`.

### Module B: `spo2_difference.v` (Absolute Difference Calculator)
- **Type:** Pure Combinational.
- **Inputs:** `rh_spo2[6:0]`, `foot_spo2[6:0]`.
- **Outputs:** `diff_out[6:0]`, `rh_ge_foot`.
- **Internal Hardware:**
  - 7-bit unsigned magnitude comparator determining `rh_ge_foot = (rh_spo2 >= foot_spo2)`.
  - Two 7-bit unsigned binary subtractors (or one shared subtractor with input swap MUXes):
    - `diff_rf = rh_spo2 - foot_spo2`
    - `diff_fr = foot_spo2 - rh_spo2`
  - 7-bit 2:1 multiplexer selecting `diff_out = rh_ge_foot ? diff_rf : diff_fr`.
  - Zero overflow possible because both operands are unsigned 7-bit integers in $[0, 100]$, so $0 \le D \le 100 < 127$.

### Module C: `threshold_comparator.v` (Parallel Threshold Comparator Unit)
- **Type:** Pure Combinational.
- **Inputs:** `rh_spo2[6:0]`, `foot_spo2[6:0]`, `diff_in[6:0]`.
- **Outputs:**
  - `rh_lt_90` ($R < 90$), `foot_lt_90` ($F < 90$)
  - `rh_lt_95` ($R < 95$), `foot_lt_95` ($F < 95$)
  - `rh_ge_95` ($R \ge 95$), `foot_ge_95` ($F \ge 95$)
  - `diff_gt_3` ($D > 3$), `diff_le_3` ($D \le 3$)
- **Internal Hardware:**
  - Five dedicated 7-bit magnitude comparators against constant binary thresholds:
    - `90` = `7'b101_1010`
    - `95` = `7'b101_1111`
    - `3`  = `7'b000_0011`
  - Complementary flags (`lt_95 = ~ge_95`, `diff_le_3 = ~diff_gt_3`) derived via inverters to minimize gate count while exposing all required ADDC signals explicitly.

### Module D: `algorithm_2011.v` (Algorithm 1 Engine — Original 2011 AAP)
- **Type:** Sequential FSM + Independent Combinational Decision Logic + Independent Counters + Output Registers.
- **Parameters:** `MAX_RETESTS = 2`.
- **Inputs:** `clk`, `reset`, `session_start`, `engine_en`, `eval_strobe`, `retest_ready`, `sys_error`, `rh_lt_90`, `foot_lt_90`, `rh_ge_95`, `foot_ge_95`, `diff_le_3`, `diff_gt_3`.
- **Outputs:** `result[1:0]`, `state_out[3:0]`, `retest_cnt[1:0]`, `meas_cnt[1:0]`, `need_retest`, `done`, `error_out`.
- **Independent Decision Logic:**
  - `imm_fail = rh_lt_90 | foot_lt_90`
  - `pass_cond = (~imm_fail) & (rh_ge_95 | foot_ge_95) & diff_le_3`
  - `retest_cond = (~imm_fail) & (~pass_cond)`
- **Independent Sequential Hardware:**
  - 4-bit FSM state register (`IDLE`, `INPUT_CAPTURE`, `INITIAL_EVALUATION`, `RETEST_REQUIRED`, `RETEST_CAPTURE`, `RETEST_EVALUATION`, `SCREEN_PASS`, `SCREEN_FAIL`, `ERROR`).
  - 2-bit synchronous `retest_cnt` (counts `0 → 1 → 2`).
  - 2-bit synchronous `meas_cnt` (counts `0 → 1 → 2 → 3`).
  - Registered `result[1:0]` output register.

### Module E: `algorithm_updated.v` (Algorithm 2 Engine — Updated 2025 AAP)
- **Type:** Sequential FSM + Independent Combinational Decision Logic + Independent Counters + Output Registers.
- **Parameters:** `MAX_RETESTS = 1`.
- **Inputs:** `clk`, `reset`, `session_start`, `engine_en`, `eval_strobe`, `retest_ready`, `sys_error`, `rh_lt_90`, `foot_lt_90`, `rh_ge_95`, `foot_ge_95`, `diff_le_3`, `diff_gt_3`.
- **Outputs:** `result[1:0]`, `state_out[3:0]`, `retest_cnt[1:0]`, `meas_cnt[1:0]`, `need_retest`, `done`, `error_out`.
- **Independent Decision Logic:**
  - `imm_fail = rh_lt_90 | foot_lt_90`
  - `pass_cond = (~imm_fail) & (rh_ge_95 & foot_ge_95) & diff_le_3`  *(BOTH sites $\ge 95\%$)*
  - `retest_cond = (~imm_fail) & (~pass_cond)`
- **Independent Sequential Hardware:**
  - Dedicated 4-bit FSM state register (completely independent from Module D).
  - Dedicated 2-bit synchronous `retest_cnt` (counts `0 → 1`).
  - Dedicated 2-bit synchronous `meas_cnt` (counts `0 → 1 → 2`).
  - Dedicated registered `result[1:0]` output register.

### Module F: `control_unit.v` & `timer_counter.v` (Coordinator & Parameterized Retest Timer)
- **`control_unit.v` (Sequential FSM):**
  - Latches `MODE` on `START` into `mode_reg[1:0]` so mid-session mode switches cannot corrupt an active screening run.
  - Generates `alg1_en` (`mode_reg != 2'b10`) and `alg2_en` (`mode_reg != 2'b01`).
  - Coordinates capture windows (`READY_FOR_SAMPLE`): only asserts `capture_en` when `SAMPLE_VALID` arrives during an active capture state (prevents unintended captures while idle, waiting on the timer, or finished).
  - Triggers `timer_start` whenever at least one enabled engine asserts `need_retest` and neither enabled engine is still evaluating.
  - Handles `input_error` cleanly by asserting `sys_error` to active engines and halting the session until `RESET` or a fresh `START`.
- **`timer_counter.v` (Parameterized Sequential Counter):**
  - Parameterized `WAIT_CYCLES` (default `10` cycles for simulation; `COUNTER_WIDTH` sized appropriately).
  - Counts from `0` to `WAIT_CYCLES - 1` when started, asserting `timer_done` for 1 clock cycle upon expiration.
  - Clearly abstracts the 1-hour real-world clinical retest wait interval into a controllable hardware clock count.

### Module G: `comparison_unit.v` (Dual-Algorithm Outcome Comparator)
- **Type:** Pure Combinational.
- **Inputs:** `mode_reg[1:0]`, `alg1_result[1:0]`, `alg2_result[1:0]`, `sys_error`.
- **Outputs:** `both_pass`, `both_fail`, `both_retest`, `outcome_diff`, `comp_valid`.
- **Behavior:**
  - Active only when `dual_mode = (mode_reg == 2'b00) || (mode_reg == 2'b11)` AND `!sys_error` AND both engines have non-zero results (`alg1_result != 2'b00 && alg2_result != 2'b00`).
  - Mutually exclusive flags:
    - `both_pass   = comp_valid & (alg1_result == 2'b01) & (alg2_result == 2'b01)`
    - `both_fail   = comp_valid & (alg1_result == 2'b11) & (alg2_result == 2'b11)`
    - `both_retest = comp_valid & (alg1_result == 2'b10) & (alg2_result == 2'b10)`
    - `outcome_diff = comp_valid & (alg1_result != alg2_result)`

### Module H: `output_decoder.v` (Display & Status Interface)
- **Type:** Pure Combinational.
- **Inputs:** `alg1_result[1:0]`, `alg2_result[1:0]`, `diff_in[6:0]`, `error_flag`.
- **Outputs:** `led_alg1[2:0]`, `led_alg2[2:0]`, `diff_seg_tens[6:0]`, `diff_seg_ones[6:0]`.
- **Internal Hardware:**
  - Two 2-to-3 result decoders mapping `{NONE, PASS, RETEST, FAIL}` to `{FAIL_LED, RETEST_LED, PASS_LED}` (forced `3'b000` on `error_flag`).
  - Binary-to-BCD converter for `diff_in[6:0]` (values `0`–`99`, saturated/indicated if `100`) feeding two standard 4-bit-to-7-segment decoders (`DIFF_SEG_TENS`, `DIFF_SEG_ONES`).

---

## 5. Combinational vs. Sequential Hardware Inventory (ADDC Summary)

| Category | Hardware Components Used | Modules |
|---|---|---|
| **Combinational Circuits** | 7-bit magnitude comparators (`>100`, `>=`, `<90`, `>=95`, `>3`), 7-bit unsigned binary subtractors, 7-bit 2:1 MUX, AND/OR/NOT decision logic, 2-bit outcome comparator, 2-to-3 LED decoders, Binary-to-BCD & 7-segment decoders, FSM next-state logic | `input_interface`, `spo2_difference`, `threshold_comparator`, `algorithm_2011`, `algorithm_updated`, `comparison_unit`, `output_decoder` |
| **Sequential Circuits** | Synchronous 7-bit input data registers, 1-bit error/strobe registers, 2-bit mode register, 4-bit FSM state registers (×2 engines + control FSM), 2-bit retest counters (×2), 2-bit measurement counters (×2), parameterized down/up retest timer counter, 2-bit output result registers (×2) | `input_interface`, `control_unit`, `timer_counter`, `algorithm_2011`, `algorithm_updated` |

---

## 6. Planned Repository Structure (Target for Phase 4+)

```text
ADDC_PBL/
├── rtl/
│   ├── cchd_top.v
│   ├── input_interface.v
│   ├── spo2_difference.v
│   ├── threshold_comparator.v
│   ├── algorithm_2011.v
│   ├── algorithm_updated.v
│   ├── control_unit.v
│   ├── comparison_unit.v
│   ├── timer_counter.v
│   └── output_decoder.v
├── testbench/
│   ├── tb_cchd_top.v
│   ├── tb_algorithm_2011.v
│   └── tb_algorithm_updated.v
├── simulation/
├── diagrams/
├── documentation/
│   ├── PHASE1_ALGORITHM_SPECIFICATION.md
│   └── PHASE2_DIGITAL_ARCHITECTURE.md
├── PROJECT_STATUS.md
├── REQUIREMENTS_TRACEABILITY.md
└── README.md
```
