# REQUIREMENTS_TRACEABILITY.md

**Project:** Dual-Algorithm CCHD Pulse-Oximetry Screening Engine  
**Purpose:** Maps every project requirement to its verified specification, target RTL module, and verification test case(s). Updated across all development phases.

---

| Req ID | Requirement Description | Source / Specification | Target RTL Module(s) | Verification Test Case(s) | Status |
|---|---|---|---|---|---|
| **REQ-01** | Accept 7-bit unsigned `RH_SPO2` and `FOOT_SPO2` (0–100) | Prompt §4 | `input_interface.v` | Cat. A, B, C, D, F | Arch Defined |
| **REQ-02** | Detect invalid SpO₂ inputs ($>100$) and prevent normal evaluation | Prompt §4 | `input_interface.v`, `control_unit.v` | Cat. F (RH/FOOT > 100) | Arch Defined |
| **REQ-03** | Capture inputs synchronously using `CLK`, `RESET`, `START`, `SAMPLE_VALID` | Prompt §4, §5A | `input_interface.v`, `control_unit.v` | Cat. F (Reset, missing valid) | Arch Defined |
| **REQ-04** | Support `MODE` selection (Alg 1, Alg 2, or Dual Comparison) | Prompt §4 | `control_unit.v`, `cchd_top.v` | Cat. A–E (Mode tests) | Arch Defined |
| **REQ-05** | Compute unsigned absolute difference $D = \|R - F\|$ without overflow | Prompt §5B | `spo2_difference.v` | Cat. A–D (D=0..15) | Arch Defined |
| **REQ-06** | Generate threshold flags: $<90$, $<95$, $\ge 95$, $D>3$, $D\le 3$ | Prompt §5C | `threshold_comparator.v` | Cat. D (90, 94, 95, D=3, D=4) | Arch Defined |
| **REQ-07** | Implement 2011 AAP Immediate FAIL ($R<90 \lor F<90$) | Kemper 2011, §3 | `algorithm_2011.v` | Cat. B, D (`tb_algorithm_2011.v`) | Arch Defined |
| **REQ-08** | Implement 2011 AAP PASS ($(R\ge 95 \lor F\ge 95) \land D\le 3$) | Kemper 2011, §3 | `algorithm_2011.v` | Cat. A, C, D (`tb_algorithm_2011.v`) | Arch Defined |
| **REQ-09** | Implement 2011 AAP RETEST (up to 2 retests / 3 total measurements) | Kemper 2011, §3, §6 | `algorithm_2011.v` | Cat. C, E (`tb_algorithm_2011.v`) | Arch Defined |
| **REQ-10** | Implement 2025 AAP Immediate FAIL ($R<90 \lor F<90$) | Oster 2025, §3 | `algorithm_updated.v` | Cat. B, D (`tb_algorithm_updated.v`) | Arch Defined |
| **REQ-11** | Implement 2025 AAP PASS ($(R\ge 95 \land F\ge 95) \land D\le 3$) | Oster 2025, §3 | `algorithm_updated.v` | Cat. A, C, D (`tb_algorithm_updated.v`) | Arch Defined |
| **REQ-12** | Implement 2025 AAP RETEST (1 retest / 2 total measurements) | Oster 2025, §3, §6 | `algorithm_updated.v` | Cat. C, E (`tb_algorithm_updated.v`) | Arch Defined |
| **REQ-13** | Maintain independent FSMs, retest counters, and output registers | Prompt §5D, §5E, §14 | `algorithm_2011.v`, `algorithm_updated.v` | `tb_cchd_top.v` (Divergence tests) | Arch Defined |
| **REQ-14** | Model 1-hour retest interval via parameterized timer/counter | Prompt §6 | `timer_counter.v` | Cat. E (Timed retest sequence) | Arch Defined |
| **REQ-15** | Compare outcomes: `BOTH_PASS`, `BOTH_FAIL`, `BOTH_RETEST`, `OUTCOME_DIFF` | Prompt §5G | `comparison_unit.v` | Cat. A–E (`tb_cchd_top.v`) | Arch Defined |
| **REQ-16** | Decode outputs (results, stage, count, difference, comparison, 7-seg) | Prompt §5H | `output_decoder.v` | `tb_cchd_top.v` | Arch Defined |
| **REQ-17** | Synthesizable Verilog-2001 with clean sequential/combinational split | Prompt §8 | All `rtl/*.v` | Synthesis & lint check | Pending (Phase 4) |
| **REQ-18** | Demonstrate inter-algorithm divergence (combinational & sequential) | Prompt §9 | `cchd_top.v` | Cat. C (`94/96`), Cat. E (2nd retest) | Arch Defined |
