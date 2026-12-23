# Phase 1: Research, Algorithm Validation & Project Specification

## Dual-Algorithm Critical Congenital Heart Disease (CCHD) Pulse-Oximetry Screening Engine

> **Academic Disclaimer:** This project is an undergraduate **Analysis and Design of Digital Circuits (ADDC)** hardware design and simulation project. It is **NOT** a clinically validated medical device and must **NEVER** be used to diagnose CCHD or make patient-care decisions.

---

## 1. Authoritative Clinical References

1. **Original 2011 AAP Screening Algorithm:**
   - Kemper AR, Mahle WT, Martin GR, Cooley WC, Kumar P, Morrow WR, Kelm K, Pearson GD, Glidewell J, Grosse SD, Howell RR. *"Strategies for Implementing Screening for Critical Congenital Heart Disease."* **Pediatrics**, November 2011; 128(5): e1259–e1267.
   - Endorsed by the American Academy of Pediatrics (AAP), American Heart Association (AHA), and American College of Cardiology Foundation (ACCF).
2. **Updated 2025 AAP Clinical Report (Updated Algorithm):**
   - Oster ME, Pinto NM, Pramanik AK, et al. (AAP Section on Cardiology and Cardiac Surgery & Committee on Fetus and Newborn). *"Newborn Screening for Critical Congenital Heart Disease: A New Algorithm and Other Updated Recommendations."* **Pediatrics**, January 2025; 155(1): e2024069667.
   - URL: https://publications.aap.org/pediatrics/article/155/1/e2024069667/200337/Newborn-Screening-for-Critical-Congenital-Heart
3. **CDC Clinical Screening Guidance:**
   - Centers for Disease Control and Prevention (CDC). *"Clinical Screening and Diagnosis for Critical Congenital Heart Defects (CCHDs)."*
   - URL: https://www.cdc.gov/heart-defects/hcp/screening/

---

## 2. Verified Algorithm Specifications

Let:
- $R = \text{RH\_SPO2}$ (Preductal oxygen saturation, right hand, integer $0\text{--}100\%$)
- $F = \text{FOOT\_SPO2}$ (Postductal oxygen saturation, either foot, integer $0\text{--}100\%$)
- $D = |R - F|$ (Absolute preductal–postductal SpO₂ difference)
- Any reading with $R > 100$ or $F > 100$ is **INVALID** and must raise an `ERROR` condition rather than being evaluated as a valid screening measurement.

---

### 2.1 Algorithm 1 — Original 2011 AAP Screening Algorithm (Kemper et al., 2011)

| Parameter | Verified Specification |
|---|---|
| **Measurement Sites** | Preductal: Right Hand ($R$); Postductal: Either Foot ($F$) |
| **Immediate FAIL Condition** | $R < 90\%$ **OR** $F < 90\%$ (on initial measurement or any retest; no further retest permitted) |
| **PASS Condition** | $(R \ge 95\% \text{ OR } F \ge 95\%)$ **AND** $D \le 3\%$ |
| **Indeterminate / RETEST Condition** | $(R \ge 90\% \text{ AND } F \ge 90\%)$ **AND** $[(R < 95\% \text{ AND } F < 95\%) \text{ OR } (D > 3\%)]$ |
| **Permitted Retests** | Up to **2 retests** (maximum **3 total measurements**: Initial, Retest 1, Retest 2) |
| **Clinical Retest Interval** | **1 hour** between consecutive measurements (represented in hardware by a parameterized simulation timer) |
| **Final FAIL Condition** | Immediate FAIL on any measurement, **OR** indeterminate result on the 3rd measurement (Retest 2, when retest count reaches 2) |

#### Algorithm 1 (2011) Decision Table (Valid Inputs: $0 \le R, F \le 100$)

| Case | $R < 90$ | $F < 90$ | $R \ge 95$ | $F \ge 95$ | $D > 3$ | Initial / Retest 1 Decision | Retest 2 (3rd Meas.) Decision |
|---|---|---|---|---|---|---|---|
| 1 | 1 | X | X | X | X | **FAIL** (Immediate) | **FAIL** (Immediate) |
| 2 | 0 | 1 | X | X | X | **FAIL** (Immediate) | **FAIL** (Immediate) |
| 3 | 0 | 0 | 1 | 1 | 0 | **PASS** | **PASS** |
| 4 | 0 | 0 | 1 | 0 | 0 | **PASS** *(e.g., R=95, F=92)* | **PASS** |
| 5 | 0 | 0 | 0 | 1 | 0 | **PASS** *(e.g., R=94, F=96)* | **PASS** |
| 6 | 0 | 0 | 0 | 0 | 0 | **RETEST** *(both 90–94%, D≤3)* | **FAIL** (Retests exhausted) |
| 7 | 0 | 0 | X | X | 1 | **RETEST** *(D ≥ 4%)* | **FAIL** (Retests exhausted) |

*Note on Case 4 & Case 5:* If one site is $\ge 95\%$ and $D \le 3\%$, the other site is mathematically guaranteed to be $\ge 92\%$, so it cannot be $< 90\%$. All valid $(R, F)$ pairs map to exactly one mutually exclusive outcome.

---

### 2.2 Algorithm 2 — Updated 2025 AAP-Endorsed Screening Algorithm (Oster et al., 2025)

| Parameter | Verified Specification |
|---|---|
| **Measurement Sites** | Preductal: Right Hand ($R$); Postductal: Either Foot ($F$) |
| **Immediate FAIL Condition** | $R < 90\%$ **OR** $F < 90\%$ (on initial measurement or retest; no further retest permitted) |
| **PASS Condition** | $(R \ge 95\% \text{ AND } F \ge 95\%)$ **AND** $D \le 3\%$ |
| **Indeterminate / RETEST Condition** | $(R \ge 90\% \text{ AND } F \ge 90\%)$ **AND** $[(R < 95\% \text{ OR } F < 95\%) \text{ OR } (D > 3\%)]$ |
| **Permitted Retests** | **1 retest only** (maximum **2 total measurements**: Initial, Retest 1) |
| **Clinical Retest Interval** | **1 hour** between initial screen and single retest (represented in hardware by a parameterized simulation timer) |
| **Final FAIL Condition** | Immediate FAIL on any measurement, **OR** indeterminate result on the 2nd measurement (Retest 1, when retest count reaches 1) |

#### Algorithm 2 (2025) Decision Table (Valid Inputs: $0 \le R, F \le 100$)

| Case | $R < 90$ | $F < 90$ | $R \ge 95$ | $F \ge 95$ | $D > 3$ | Initial Screen Decision | Retest 1 (2nd Meas.) Decision |
|---|---|---|---|---|---|---|---|
| 1 | 1 | X | X | X | X | **FAIL** (Immediate) | **FAIL** (Immediate) |
| 2 | 0 | 1 | X | X | X | **FAIL** (Immediate) | **FAIL** (Immediate) |
| 3 | 0 | 0 | 1 | 1 | 0 | **PASS** | **PASS** |
| 4 | 0 | 0 | 1 | 0 | 0 | **RETEST** *(F in 92–94%)* | **FAIL** (Retest exhausted) |
| 5 | 0 | 0 | 0 | 1 | 0 | **RETEST** *(R in 92–94%)* | **FAIL** (Retest exhausted) |
| 6 | 0 | 0 | 0 | 0 | 0 | **RETEST** *(both 90–94%, D≤3)* | **FAIL** (Retest exhausted) |
| 7 | 0 | 0 | X | X | 1 | **RETEST** *(D ≥ 4%)* | **FAIL** (Retest exhausted) |

---

## 3. Detailed Comparison of the Two Algorithms

| Feature / Rule | Algorithm 1 (2011 AAP) | Algorithm 2 (2025 AAP) | Hardware Implication |
|---|---|---|---|
| **Immediate FAIL Threshold** | $R < 90$ OR $F < 90$ | $R < 90$ OR $F < 90$ | Same comparator flag (`rh_lt_90 \| foot_lt_90`), evaluated independently in each engine |
| **PASS Site Requirement** | **EITHER** site $\ge 95\%$ (`rh_ge_95 \| foot_ge_95`) | **BOTH** sites $\ge 95\%$ (`rh_ge_95 & foot_ge_95`) | OR gate vs. AND gate in combinational decision logic |
| **PASS Difference Requirement** | $D \le 3\%$ (`diff_le_3`) | $D \le 3\%$ (`diff_le_3`) | Identical difference comparator threshold ($|R-F| \le 3$) |
| **RETEST Site Condition** | **BOTH** sites $90\text{--}94\%$ (or $D > 3\%$) | **EITHER** site $90\text{--}94\%$ (or $D > 3\%$) | Complement of PASS within $\ge 90\%$ region differs in Cases 4 & 5 |
| **Max Permitted Retests** | **2 retests** (up to 3 total screens) | **1 retest** (up to 2 total screens) | Separate retest counters with distinct terminal count comparators (`MAX_RETESTS = 2` vs `1`) |
| **Clinical Retest Interval** | 1 hour | 1 hour | Parameterized timer/counter (`RETEST_WAIT_CYCLES` in simulation) |
| **Clinical Context Note** | Original universal screening baseline | Simplified protocol; higher sensitivity, shorter time to evaluation; notes room air ($\text{FiO}_2 = 21\%$) guidance | Room-air clinical precondition is noted in documentation; outside 7-bit SpO₂ RTL inputs |

### Boundary Value Verification Matrix

| Boundary Test Case | $R$ | $F$ | $D = |R-F|$ | Alg 1 (2011) Initial | Alg 2 (2025) Initial | Divergence? |
|---|---|---|---|---|---|---|
| Exact 89% (below 90%) | 89 | 98 | 9 | **FAIL** | **FAIL** | No |
| Exact 90% (at lower retest boundary) | 90 | 90 | 0 | **RETEST** | **RETEST** | No |
| Exact 94% both sites | 94 | 94 | 0 | **RETEST** | **RETEST** | No |
| Exact 94% / 95% (one $\ge 95$, $D=1$) | 94 | 95 | 1 | **PASS** | **RETEST** | **YES (Combinational)** |
| Exact 94% / 96% (Test Cat. C) | 94 | 96 | 2 | **PASS** | **RETEST** | **YES (Combinational)** |
| Exact 95% / 92% ($D=3$ boundary) | 95 | 92 | 3 | **PASS** | **RETEST** | **YES (Combinational)** |
| Exact 95% / 95% ($D=0$ boundary) | 95 | 95 | 0 | **PASS** | **PASS** | No |
| Exact $D=3\%$ both $\ge 95\%$ | 98 | 95 | 3 | **PASS** | **PASS** | No |
| Exact $D=4\%$ both $\ge 95\%$ | 99 | 95 | 4 | **RETEST** | **RETEST** | No |
| 2nd consecutive indeterminate ($93, 93$ twice) | 93 | 93 | 0 | **RETEST** (1 of 2) | **FAIL** (1 of 1 exhausted) | **YES (Sequential)** |
| Invalid input ($>100$) | 101 | 98 | — | **ERROR** | **ERROR** | No (Input fault) |

> **Important Observation on Prompt Test Category C (`RH = 94, FOOT = 96`):**
> Under the verified 2011 AAP rule ($\ge 95\%$ in *either* right hand or foot AND difference $\le 3\%$), `RH = 94, FOOT = 96` ($D = 2\%$) is a **PASS** in Algorithm 1 and a **RETEST** in Algorithm 2! This confirms why deriving expected outputs strictly from verified clinical rules (Quality Control Rule 2 & Section 9) is essential—and gives us a textbook demonstration of inter-algorithm divergence.

---

## 4. Translating Clinical Rules into Digital Circuits

Each clinical rule maps directly onto fundamental ADDC combinational and sequential building blocks:

1. **7-Bit Unsigned Representation & Input Validation (Module A):**
   - SpO₂ values $0\text{--}100$ fit in 7-bit unsigned binary (`7'd0` to `7'd100`, range $0\text{--}127$).
   - Invalid detection uses two 7-bit magnitude comparators checking $R > 100$ (`7'b110_0100`) OR $F > 100$.
   - Captured on `CLK` rising edge into 7-bit D-flip-flop registers when `SAMPLE_VALID` is asserted and inputs are valid.

2. **Absolute Difference Calculator (Module B):**
   - Computes $D = |R - F|$ using unsigned binary comparison + subtraction:
     - Compare $R \ge F$ (or compute both $R - F$ and $F - R$ using 7-bit ripple-carry subtractors / two's-complement adders, and select the non-negative result via a 7-bit 2:1 multiplexer controlled by the borrow/comparator bit).

3. **Threshold Comparator Unit (Module C):**
   - Generates clean single-bit Boolean flags from 7-bit magnitude comparators:
     - `rh_lt_90` ($R < 90$), `foot_lt_90` ($F < 90$)
     - `rh_ge_95` ($R \ge 95$), `foot_ge_95` ($F \ge 95$)
     - `rh_lt_95` ($\overline{\text{rh\_ge\_95}}$), `foot_lt_95` ($\overline{\text{foot\_ge\_95}}$)
     - `diff_gt_3` ($D > 3$), `diff_le_3` ($\overline{\text{diff\_gt\_3}}$)

4. **Independent Combinational Decision Logic + Sequential FSMs (Modules D & E):**
   - **Algorithm 1 Engine (2011):**
     - `imm_fail_1 = rh_lt_90 | foot_lt_90`
     - `pass_1     = (~imm_fail_1) & (rh_ge_95 | foot_ge_95) & diff_le_3`
     - `retest_1   = (~imm_fail_1) & (~pass_1)`
     - Independent FSM + 2-bit retest counter (`retest_cnt_1`, max = 2) + independent output registers.
   - **Algorithm 2 Engine (2025):**
     - `imm_fail_2 = rh_lt_90 | foot_lt_90`
     - `pass_2     = (~imm_fail_2) & (rh_ge_95 & foot_ge_95) & diff_le_3`
     - `retest_2   = (~imm_fail_2) & (~pass_2)`
     - Independent FSM + 1-bit/2-bit retest counter (`retest_cnt_2`, max = 1) + independent output registers.

5. **Control Unit & Parameterized Timer (Module F):**
   - Manages session start (`START`), reset (`RESET`), `MODE` selection (Alg 1 only, Alg 2 only, or Dual Comparison mode), sample capture strobes, and the parameterized retest-interval timer (`timer_counter.v`) representing the 1-hour clinical wait in a small number of simulation clock cycles.

6. **Comparison Unit (Module G) & Output Interface (Module H):**
   - Pure combinational logic comparing the registered status outputs of Engine 1 and Engine 2 to assert `BOTH_PASS`, `BOTH_FAIL`, `BOTH_RETEST`, or `OUTCOME_DIFF`.
   - Output decoder driving status LEDs and 7-segment BCD/hex representations of $D$, stage, and measurement counts.

---

## 5. Proposed High-Level Architecture (Preview for Phase 2)

```
                  +--------------------------------------------------+
RH_SPO2[6:0] ---->|                                                  |
FOOT_SPO2[6:0] -->|  Module A: Input Interface (Reg + Range Check)   |---> INPUT_ERROR
SAMPLE_VALID ---->|                                                  |
                  +----------------+----------------+----------------+
                                   | R[6:0], F[6:0] |
                    +--------------+                +------------------+
                    v                                                  v
      +---------------------------+                     +-----------------------------+
      | Module B: Abs. Difference |--- D[6:0] --------->| Module C: Threshold         |
      |   DIFF = |R - F|          |                     |   Comparator Unit           |
      +---------------------------+                     | (<90, >=95, <95, >3, <=3)   |
                                                        +--------------+--------------+
                                                                       | Flags
CLK, RESET,                                             +--------------+--------------+
START, MODE ------> +-------------------------+         v                             v
                    | Module F: Control Unit  |  +---------------+           +-----------------+
                    |  + Retest Timer Counter |->| Module D:     |           | Module E:       |
                    +-------------------------+  | Alg 1 (2011)  |           | Alg 2 (2025)    |
                                                 | FSM + Cnt(2)  |           | FSM + Cnt(1)    |
                                                 +-------+-------+           +--------+--------+
                                                         | Status 1                   | Status 2
                                                         +------------+  +------------+
                                                                      v  v
                                                           +------------------------+
                                                           | Module G: Comparison   |
                                                           | Unit (Match / Diff)    |
                                                           +-----------+------------+
                                                                       v
                                                           +------------------------+
                                                           | Module H: Output       |
                                                           | Decoder & Display I/F  |
                                                           +------------------------+
```
