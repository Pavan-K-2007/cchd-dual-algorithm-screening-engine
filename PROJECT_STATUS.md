# PROJECT_STATUS.md

**Project Title:** Dual-Algorithm Critical Congenital Heart Disease (CCHD) Pulse-Oximetry Screening Engine  
**Course:** Analysis and Design of Digital Circuits (ADDC) — 3rd Semester Undergraduate Engineering  
**GitHub Repository:** https://github.com/Pavan-K-2007/cchd-dual-algorithm-screening-engine (Public)  
**Last Updated:** 2026-12-23  

---

## Phase Completion Tracker

| Phase | Description | Status | Deliverable |
|---|---|---|---|
| **Phase 1** | Research & Algorithm Specification | **APPROVED** | [PHASE1_ALGORITHM_SPECIFICATION.md](documentation/PHASE1_ALGORITHM_SPECIFICATION.md) |
| **Phase 2** | Digital Architecture | **APPROVED** | [PHASE2_DIGITAL_ARCHITECTURE.md](documentation/PHASE2_DIGITAL_ARCHITECTURE.md) |
| **Phase 3** | Logic & FSM Design | **APPROVED** | [PHASE3_LOGIC_AND_FSM_DESIGN.md](documentation/PHASE3_LOGIC_AND_FSM_DESIGN.md) |
| **Phase 4** | Verilog HDL Implementation | **COMPLETED — Awaiting User Approval** | 10 synthesizable Verilog-2001 modules in `rtl/` |
| **Phase 5** | Simulation & Verification | Pending | Testbenches in `testbench/`, simulation logs, VCD waveforms |
| **Phase 6** | FPGA Implementation (Optional) | Pending (On Request) | Constraints, synthesis guide, Basys 3 / Nexys A7 mapping |
| **Phase 7** | Final Documentation | Pending | Full 24-section engineering report, diagrams, viva Q&A |

---

## Phase 4 RTL Modules Delivered (`rtl/`)

| Module | File | Description |
|---|---|---|
| Module A | `rtl/input_interface.v` | Gate-minimized `>100` validator + 7-bit synchronous SpO₂ input registers |
| Module B | `rtl/spo2_difference.v` | Two 7-bit two's-complement subtractors + 7-bit 2:1 MUX (`\|RH - FOOT\|`) |
| Module C | `rtl/threshold_comparator.v` | Minimized gate-level `<90`, `<95`, `>=95`, `>3`, `<=3` comparators |
| Module D | `rtl/algorithm_2011.v` | Independent 2011 AAP engine (OR gate for `>=95%`, Moore FSM, `MAX_RETESTS=2`) |
| Module E | `rtl/algorithm_updated.v` | Independent 2025 AAP engine (AND gate for `>=95%`, Moore FSM, `MAX_RETESTS=1`) |
| Module F | `rtl/control_unit.v` | 8-state session coordinator FSM with `MODE` latching and capture gating |
| Timer | `rtl/timer_counter.v` | Parameterized `WAIT_CYCLES` retest timer (1-hr clinical wait abstraction) |
| Module G | `rtl/comparison_unit.v` | Dual-mode outcome comparator (`BOTH_PASS`, `BOTH_FAIL`, `BOTH_RETEST`, `OUTCOME_DIFF`) |
| Module H | `rtl/output_decoder.v` | Status LED decoders + Binary-to-BCD + active-low dual 7-segment decoders |
| Top | `rtl/cchd_top.v` | Full top-level hardware integration |

---

## Open Issues / Pending Decisions

- `iverilog` was not detected on system `PATH`; in Phase 5 we will check local tool installations or install Icarus Verilog (`iverilog`/`vvp`) to compile and run all unit and top-level testbenches and generate VCD waveforms.
- Awaiting user approval of **Phase 4** before proceeding to **Phase 5 (Simulation and Verification)**.
