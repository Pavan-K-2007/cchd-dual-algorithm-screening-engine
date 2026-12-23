# REQUIREMENTS_TRACEABILITY.md

**Project:** Dual-Algorithm CCHD Pulse-Oximetry Screening Engine  
**Purpose:** Maps every project requirement to its verified specification, target RTL module, and verification test case(s). Updated across all development phases.

---

| Req ID | Requirement Description | Source / Specification | Target RTL Module(s) | Verification Test Case(s) | Status |
|---|---|---|---|---|---|
| **REQ-01** | Accept 7-bit unsigned `RH_SPO2` and `FOOT_SPO2` (0–100) | Prompt §4 | `rtl/input_interface.v` | Cat. A, B, C, D, F | RTL Implemented |
| **REQ-02** | Detect invalid SpO₂ inputs ($>100$) via $b_6 b_5(b_4+b_3+b_2(b_1+b_0))$ | Prompt §4, Phase 3 §1.1 | `rtl/input_interface.v`, `rtl/control_unit.v` | Cat. F (RH/FOOT > 100) | RTL Implemented |
| **REQ-03** | Capture inputs synchronously using `CLK`, `RESET`, `START`, `SAMPLE_VALID` | Prompt §4, §5A | `rtl/input_interface.v`, `rtl/control_unit.v` | Cat. F (Reset, missing valid) | RTL Implemented |
| **REQ-04** | Support `MODE` selection (Alg 1, Alg 2, or Dual Comparison) | Prompt §4, Phase 3 §2.4 | `rtl/control_unit.v`, `rtl/cchd_top.v` | Cat. A–E (Mode tests) | RTL Implemented |
| **REQ-05** | Compute unsigned absolute difference $D = \|R - F\|$ via subtractors + MUX | Prompt §5B, Phase 3 §1.2 | `rtl/spo2_difference.v` | Cat. A–D (D=0..15) | RTL Implemented |
| **REQ-06** | Generate threshold flags: $<90$, $<95$, $\ge 95$, $D>3$, $D\le 3$ | Prompt §5C, Phase 3 §1.3 | `rtl/threshold_comparator.v` | Cat. D (90, 94, 95, D=3, D=4) | RTL Implemented |
| **REQ-07** | Implement 2011 AAP Immediate FAIL ($L_R + L_F$) | Kemper 2011, Phase 3 §1.4 | `rtl/algorithm_2011.v` | Cat. B, D (`tb_algorithm_2011.v`) | RTL Implemented |
| **REQ-08** | Implement 2011 AAP PASS ($\overline{F_{\text{imm}}}(H_R + H_F)E_D$) | Kemper 2011, Phase 3 §1.4 | `rtl/algorithm_2011.v` | Cat. A, C, D (`tb_algorithm_2011.v`) | RTL Implemented |
| **REQ-09** | Implement 2011 AAP Moore FSM + 2-bit retest counter (`max=2`) | Kemper 2011, Phase 3 §2.2 | `rtl/algorithm_2011.v` | Cat. C, E (`tb_algorithm_2011.v`) | RTL Implemented |
| **REQ-10** | Implement 2025 AAP Immediate FAIL ($L_R + L_F$) | Oster 2025, Phase 3 §1.4 | `rtl/algorithm_updated.v` | Cat. B, D (`tb_algorithm_updated.v`) | RTL Implemented |
| **REQ-11** | Implement 2025 AAP PASS ($\overline{F_{\text{imm}}}(H_R \cdot H_F)E_D$) | Oster 2025, Phase 3 §1.4 | `rtl/algorithm_updated.v` | Cat. A, C, D (`tb_algorithm_updated.v`) | RTL Implemented |
| **REQ-12** | Implement 2025 AAP Moore FSM + retest counter (`max=1`) | Oster 2025, Phase 3 §2.3 | `rtl/algorithm_updated.v` | Cat. C, E (`tb_algorithm_updated.v`) | RTL Implemented |
| **REQ-13** | Maintain independent FSMs, retest counters, and output registers | Prompt §5D, §5E, §14 | `rtl/algorithm_2011.v`, `rtl/algorithm_updated.v` | `tb_cchd_top.v` (Divergence tests) | RTL Implemented |
| **REQ-14** | Model 1-hour retest interval via parameterized timer/counter | Prompt §6, Phase 3 §2.5 | `rtl/timer_counter.v` | Cat. E (Timed retest sequence) | RTL Implemented |
| **REQ-15** | Compare outcomes: `BOTH_PASS`, `BOTH_FAIL`, `BOTH_RETEST`, `OUTCOME_DIFF` | Prompt §5G, Phase 3 §1.5 | `rtl/comparison_unit.v` | Cat. A–E (`tb_cchd_top.v`) | RTL Implemented |
| **REQ-16** | Decode outputs (LEDs + 7-segment display for difference) | Prompt §5H, Phase 3 §1.6 | `rtl/output_decoder.v` | `tb_cchd_top.v` | RTL Implemented |
| **REQ-17** | Synthesizable Verilog-2001 with clean sequential/combinational split | Prompt §8 | All `rtl/*.v` | Phase 5 compile & lint check | RTL Implemented |
| **REQ-18** | Demonstrate inter-algorithm divergence (combinational & sequential) | Prompt §9, Phase 3 §1.4/2.3 | `rtl/cchd_top.v` | Cat. C (`94/96`), Cat. E (2nd retest) | RTL Implemented |
