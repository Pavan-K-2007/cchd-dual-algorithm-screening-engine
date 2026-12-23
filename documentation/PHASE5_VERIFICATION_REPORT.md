# Phase 5: Simulation & Verification Report

## Dual-Algorithm Critical Congenital Heart Disease (CCHD) Pulse-Oximetry Screening Engine

> **Academic Disclaimer:** All simulation results below verify digital circuit behavior against the documented clinical algorithm specifications. Simulation results do **NOT** constitute clinical validation.

---

## 1. Verification Environment

- **Simulator:** AMD Vivado Simulator (`xvlog` / `xelab` / `xsim` v2026.1, 64-bit)
- **HDL Standard:** Synthesizable Verilog-2001 (Zero RTL compiler warnings)
- **Clock Period:** 10 ns (100 MHz nominal simulation clock)
- **Parameterized Retest Timer:** `WAIT_CYCLES = 6` in top-level simulation (representing the 1-hour clinical retest interval)
- **Automation Script:** [run_vivado_sim.ps1](../simulation/run_vivado_sim.ps1) (plus [run_sim.ps1](../simulation/run_sim.ps1) for Icarus Verilog compatibility)
- **Generated VCD Waveforms:**
  - `simulation/alg_2011.vcd` (10.6 KB)
  - `simulation/alg_updated.vcd` (7.9 KB)
  - `simulation/cchd_top.vcd` (56.0 KB)

---

## 2. Executive Summary

| Testbench | Scope | Passed | Failed | Result |
|---|---|---|---|---|
| `testbench/tb_algorithm_2011.v` | Standalone Module D (2011 AAP Engine, `MAX_RETESTS = 2`) | **10** | **0** | **ALL PASSED** |
| `testbench/tb_algorithm_updated.v` | Standalone Module E (2025 AAP Engine, `MAX_RETESTS = 1`) | **6** | **0** | **ALL PASSED** |
| `testbench/tb_cchd_top.v` | Full System Integration (`cchd_top`, Categories A–F) | **30** | **0** | **ALL PASSED** |
| **TOTAL** | **All Unit & System Verification Cases** | **46** | **0** | **100% PASS** |

---

## 3. Complete Top-Level Test Matrix (`tb_cchd_top.v`)

Result codes: `00` = NONE, `01` = PASS, `10` = RETEST, `11` = FAIL.

### Category A: Clear PASS Cases
| Case | Inputs (RH, FOOT) | Expected Alg 1 (2011) | Expected Alg 2 (2025) | Actual Simulated (A1 / A2 / D / Flags) | Status |
|---|---|---|---|---|---|
| CatA-1 | 98, 97 | PASS (`01`) | PASS (`01`) | `A1=01, A2=01, D=1, BOTH_PASS=1` | **PASS** |
| CatA-2 | 96, 96 | PASS (`01`) | PASS (`01`) | `A1=01, A2=01, D=0, BOTH_PASS=1` | **PASS** |
| CatA-3 | 95, 98 | PASS (`01`) | PASS (`01`) | `A1=01, A2=01, D=3, BOTH_PASS=1` | **PASS** |

### Category B: Immediate FAIL Cases ($< 90\%$)
| Case | Inputs (RH, FOOT) | Expected Alg 1 (2011) | Expected Alg 2 (2025) | Actual Simulated (A1 / A2 / D / Flags) | Status |
|---|---|---|---|---|---|
| CatB-1 | 89, 98 | FAIL (`11`) | FAIL (`11`) | `A1=11, A2=11, D=9, BOTH_FAIL=1` | **PASS** |
| CatB-2 | 98, 89 | FAIL (`11`) | FAIL (`11`) | `A1=11, A2=11, D=9, BOTH_FAIL=1` | **PASS** |
| CatB-3 | 85, 86 | FAIL (`11`) | FAIL (`11`) | `A1=11, A2=11, D=1, BOTH_FAIL=1` | **PASS** |

### Category C: RETEST & Combinational Divergence Cases
| Case | Inputs (RH, FOOT) | Expected Alg 1 (2011) | Expected Alg 2 (2025) | Actual Simulated (A1 / A2 / D / Flags) | Status |
|---|---|---|---|---|---|
| **CatC-1a** | **94, 96** | **PASS (`01`)** *(either $\ge 95$ & $D \le 3$)* | **RETEST (`10`)** *(RH $< 95$)* | `A1=01, A2=10, D=2, OUTCOME_DIFF=1` | **PASS** |
| CatC-1b | Retest 1: 96, 96 | PASS (`01`, locked, R1=0) | PASS (`01`, R2=1) | `A1=01, A2=01, D=0, BOTH_PASS=1, R1=0, R2=1` | **PASS** |
| CatC-2 | 96, 92 | RETEST (`10`, $D=4$) | RETEST (`10`, $D=4$) | `A1=10, A2=10, D=4, BOTH_RETEST=1` | **PASS** |
| CatC-3 | 95, 91 | RETEST (`10`, $D=4$) | RETEST (`10`, $D=4$) | `A1=10, A2=10, D=4, BOTH_RETEST=1` | **PASS** |

### Category D: Exact Boundary Cases (90%, 94%, 95%, D=3%, D=4%)
| Case | Inputs (RH, FOOT) | Expected Alg 1 (2011) | Expected Alg 2 (2025) | Actual Simulated (A1 / A2 / D / Flags) | Status |
|---|---|---|---|---|---|
| CatD-1 | 90, 90 (Exact 90%) | RETEST (`10`) | RETEST (`10`) | `A1=10, A2=10, D=0, BOTH_RETEST=1` | **PASS** |
| CatD-2 | 94, 94 (Exact 94%) | RETEST (`10`) | RETEST (`10`) | `A1=10, A2=10, D=0, BOTH_RETEST=1` | **PASS** |
| CatD-3 | 95, 95 (Exact 95%) | PASS (`01`) | PASS (`01`) | `A1=01, A2=01, D=0, BOTH_PASS=1` | **PASS** |
| CatD-4 | 98, 95 (Exact D=3%, both $\ge 95$) | PASS (`01`) | PASS (`01`) | `A1=01, A2=01, D=3, BOTH_PASS=1` | **PASS** |
| **CatD-5** | **95, 92 (Exact D=3%, F<95)** | **PASS (`01`)** | **RETEST (`10`)** | `A1=01, A2=10, D=3, OUTCOME_DIFF=1` | **PASS** |
| CatD-6 | 99, 95 (Exact D=4%, both $\ge 95$) | RETEST (`10`) | RETEST (`10`) | `A1=10, A2=10, D=4, BOTH_RETEST=1` | **PASS** |

### Category E: Repeated Measurements & Sequential Divergence
| Case | Sequence (RH, FOOT) | Expected Alg 1 (2011) | Expected Alg 2 (2025) | Actual Simulated | Status |
|---|---|---|---|---|---|
| CatE-1a/1b | Init `93,93` → Retest1 `96,97` | RETEST → PASS (R1=1) | RETEST → PASS (R2=1) | `BOTH_RETEST` → `BOTH_PASS`, `R1=1, R2=1` | **PASS** |
| CatE-2a/2b | Init `93,93` → Retest1 `88,95` | RETEST → FAIL (R1=1) | RETEST → FAIL (R2=1) | `BOTH_RETEST` → `BOTH_FAIL`, `D=7` | **PASS** |
| **CatE-3b** | Init `93,93` → **Retest1 `92,92`** | **RETEST (`10`, R1=1)** | **FAIL (`11`, R2=1 exhausted)** | `A1=10, A2=11, OUTCOME_DIFF=1, R1=1, R2=1` | **PASS** |
| **CatE-3c** | → **Retest2 `96,96`** | **PASS (`01`, R1=2)** | **FAIL (`11`, locked, R2=1)** | `A1=01, A2=11, OUTCOME_DIFF=1, R1=2, R2=1` | **PASS** |
| CatE-4 | `93,93` → `92,92` → `91,91` | FAIL (`11`, R1=2 exhausted) | FAIL (`11`, R2=1 exhausted) | `A1=11, A2=11, BOTH_FAIL=1, R1=2, R2=1` | **PASS** |

### Category F: Invalid Inputs, Reset, Missing `SAMPLE_VALID`, and `MODE` Isolation
| Case | Scenario | Expected Behavior | Actual Simulated | Status |
|---|---|---|---|---|
| CatF-1 | Invalid `RH=101, FOOT=96` | `ERROR_FLAG=1`, LEDs off, `COMP_VALID=0` | `ERROR_FLAG=1, LEDs=000, COMP_VALID=0` | **PASS** |
| CatF-2 | Invalid `RH=96, FOOT=127` | `ERROR_FLAG=1`, LEDs off | `ERROR_FLAG=1, LEDs=000` | **PASS** |
| CatF-3 | `SAMPLE_VALID=0` held 5 cycles | Stay in `READY_FOR_SAMPLE`, no transition | `READY_FOR_SAMPLE=1, A1=00, A2=00` | **PASS** |
| CatF-4 | `RESET=1` mid-screening (timer wait) | Clear FSMs & counters to `IDLE` / `0` | `SYS_STAGE=0, R1=0, R2=0, A1=00, A2=00` | **PASS** |
| CatF-5 | `MODE=2'b01` (Alg 1 Only) `94,96` | Alg 1=PASS, Alg 2=IDLE, `COMP_VALID=0` | `A1=01, A2=00, COMP_VALID=0, DONE=1` | **PASS** |
| CatF-6 | `MODE=2'b10` (Alg 2 Only) `98,97` | Alg 1=IDLE, Alg 2=PASS, `COMP_VALID=0` | `A1=00, A2=01, COMP_VALID=0, DONE=1` | **PASS** |

---

## 4. Verification of Inter-Algorithm Independence & Divergence

Both classes of inter-algorithm divergence predicted in Phase 1 were reproduced cleanly in hardware simulation:
1. **Combinational Divergence (`CatC-1a`, `CatD-5`):** On `RH=94, FOOT=96` ($D=2$) and `RH=95, FOOT=92` ($D=3$), Algorithm 1 immediately outputs **PASS** while Algorithm 2 outputs **RETEST**, asserting `OUTCOME_DIFF = 1`. When Retest 1 is subsequently delivered for Algorithm 2, Algorithm 1 remains locked in `SCREEN_PASS` (`ALG1_RETEST_CNT = 0`) while Algorithm 2 completes Retest 1 (`ALG2_RETEST_CNT = 1`).
2. **Sequential Divergence (`CatE-3b`, `CatE-3c`):** After two consecutive indeterminate readings (`93/93`, `92/92`), Algorithm 2 exhausts its single permitted retest and locks in **FAIL** (`R2=1`), while Algorithm 1 remains in **RETEST** (`R1=1 < 2`) and subsequently transitions to **PASS** on Retest 2 (`96/96`, `R1=2`).
