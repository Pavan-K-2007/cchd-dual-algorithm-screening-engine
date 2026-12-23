# REQUIREMENTS_TRACEABILITY.md

**Project:** Dual-Algorithm CCHD Pulse-Oximetry Screening Engine  
**Purpose:** Maps every project requirement to its verified specification, target RTL module, and verification test case(s). Updated across all development phases.

---

| Req ID | Requirement Description | Source / Specification | Target RTL Module(s) | Verification Test Case(s) | Status |
|---|---|---|---|---|---|
| **REQ-01** | Accept 7-bit unsigned `RH_SPO2` and `FOOT_SPO2` (0–100) | Prompt §4 | `rtl/input_interface.v` | CatA-1..3, CatB-1..3, CatD-1..6 | **VERIFIED (PASS)** |
| **REQ-02** | Detect invalid SpO₂ inputs ($>100$) via $b_6 b_5(b_4+b_3+b_2(b_1+b_0))$ | Prompt §4, Phase 3 §1.1 | `rtl/input_interface.v`, `rtl/control_unit.v` | CatF-1 (`101`), CatF-2 (`127`) | **VERIFIED (PASS)** |
| **REQ-03** | Capture inputs synchronously using `CLK`, `RESET`, `START`, `SAMPLE_VALID` | Prompt §4, §5A | `rtl/input_interface.v`, `rtl/control_unit.v` | CatF-3 (missing valid), CatF-4 (reset) | **VERIFIED (PASS)** |
| **REQ-04** | Support `MODE` selection (Alg 1, Alg 2, or Dual Comparison) | Prompt §4, Phase 3 §2.4 | `rtl/control_unit.v`, `rtl/cchd_top.v` | CatF-5 (`MODE_ALG1`), CatF-6 (`MODE_ALG2`) | **VERIFIED (PASS)** |
| **REQ-05** | Compute unsigned absolute difference $D = \|R - F\|$ via subtractors + MUX | Prompt §5B, Phase 3 §1.2 | `rtl/spo2_difference.v` | CatA–CatE (`D = 0,1,2,3,4,7,9`) | **VERIFIED (PASS)** |
| **REQ-06** | Generate threshold flags: $<90$, $<95$, $\ge 95$, $D>3$, $D\le 3$ | Prompt §5C, Phase 3 §1.3 | `rtl/threshold_comparator.v` | CatD-1..6 (`90, 94, 95, D=3, D=4`) | **VERIFIED (PASS)** |
| **REQ-07** | Implement 2011 AAP Immediate FAIL ($L_R + L_F$) | Kemper 2011, Phase 3 §1.4 | `rtl/algorithm_2011.v` | `tb_algorithm_2011` #4, CatB-1..3 | **VERIFIED (PASS)** |
| **REQ-08** | Implement 2011 AAP PASS ($\overline{F_{\text{imm}}}(H_R + H_F)E_D$) | Kemper 2011, Phase 3 §1.4 | `rtl/algorithm_2011.v` | `tb_algorithm_2011` #1–3, CatA, CatC-1a | **VERIFIED (PASS)** |
| **REQ-09** | Implement 2011 AAP Moore FSM + 2-bit retest counter (`max=2`) | Kemper 2011, Phase 3 §2.2 | `rtl/algorithm_2011.v` | `tb_algorithm_2011` #5–10, CatE-3/4 | **VERIFIED (PASS)** |
| **REQ-10** | Implement 2025 AAP Immediate FAIL ($L_R + L_F$) | Oster 2025, Phase 3 §1.4 | `rtl/algorithm_updated.v` | `tb_algorithm_updated` #6, CatB-1..3 | **VERIFIED (PASS)** |
| **REQ-11** | Implement 2025 AAP PASS ($\overline{F_{\text{imm}}}(H_R \cdot H_F)E_D$) | Oster 2025, Phase 3 §1.4 | `rtl/algorithm_updated.v` | `tb_algorithm_updated` #1–3, CatA, CatD-3 | **VERIFIED (PASS)** |
| **REQ-12** | Implement 2025 AAP Moore FSM + retest counter (`max=1`) | Oster 2025, Phase 3 §2.3 | `rtl/algorithm_updated.v` | `tb_algorithm_updated` #4–5, CatE-3/4 | **VERIFIED (PASS)** |
| **REQ-13** | Maintain independent FSMs, retest counters, and output registers | Prompt §5D, §5E, §14 | `rtl/algorithm_2011.v`, `rtl/algorithm_updated.v` | CatC-1a/1b, CatE-3b/3c | **VERIFIED (PASS)** |
| **REQ-14** | Model 1-hour retest interval via parameterized timer/counter | Prompt §6, Phase 3 §2.5 | `rtl/timer_counter.v` | CatC-1b, CatE-1..4, CatF-4 | **VERIFIED (PASS)** |
| **REQ-15** | Compare outcomes: `BOTH_PASS`, `BOTH_FAIL`, `BOTH_RETEST`, `OUTCOME_DIFF` | Prompt §5G, Phase 3 §1.5 | `rtl/comparison_unit.v` | CatA–CatE (`BP/BF/BR/DIFF` checked) | **VERIFIED (PASS)** |
| **REQ-16** | Decode outputs (LEDs + 7-segment display for difference) | Prompt §5H, Phase 3 §1.6 | `rtl/output_decoder.v` | CatF-1/2 (error blanking), `tb_cchd_top` | **VERIFIED (PASS)** |
| **REQ-17** | Synthesizable Verilog-2001 with clean sequential/combinational split | Prompt §8 | All `rtl/*.v` | Vivado `xvlog`/`xelab` (0 RTL warnings) | **VERIFIED (PASS)** |
| **REQ-18** | Demonstrate inter-algorithm divergence (combinational & sequential) | Prompt §9, Phase 3 §1.4/2.3 | `rtl/cchd_top.v` | CatC-1a (`94/96`), CatD-5 (`95/92`), CatE-3b/c | **VERIFIED (PASS)** |
