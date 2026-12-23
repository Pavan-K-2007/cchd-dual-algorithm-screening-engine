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
| **Phase 3** | Logic & FSM Design | **COMPLETED — Awaiting User Approval** | [PHASE3_LOGIC_AND_FSM_DESIGN.md](documentation/PHASE3_LOGIC_AND_FSM_DESIGN.md) |
| **Phase 4** | Verilog HDL Implementation | Pending | Synthesizable Verilog-2001 RTL modules in `rtl/` |
| **Phase 5** | Simulation & Verification | Pending | Testbenches in `testbench/`, simulation logs, VCD waveforms |
| **Phase 6** | FPGA Implementation (Optional) | Pending (On Request) | Constraints, synthesis guide, Basys 3 / Nexys A7 mapping |
| **Phase 7** | Final Documentation | Pending | Full 24-section engineering report, diagrams, viva Q&A |

---

## Key Design Decisions Logged

1. **Algorithm 1 (2011 AAP — Kemper et al.):** PASS requires $\ge 95\%$ in **either** RH or Foot AND $|R - F| \le 3\%$; up to **2 retests** (3 total measurements).
2. **Algorithm 2 (2025 AAP — Oster et al.):** PASS requires $\ge 95\%$ in **both** RH and Foot AND $|R - F| \le 3\%$; **1 retest** only (2 total measurements).
3. **Engine Independence:** Both algorithm engines maintain completely separate decision logic, Moore FSM state registers, retest counters, measurement counters, and output registers.
4. **Minimized Gate-Level Comparators:** Derived exact bit-level Boolean equations for $X>100$, $X\ge 95$, $X<90$, and $D>3$.
5. **Moore FSM Encoding:** 4-bit binary state encoding (`4'd0`–`4'd8`) for both algorithm engines with safe default recovery to `IDLE`.
6. **Public GitHub Repo Created:** Pushed initial Phase 1 & 2 baseline to `https://github.com/Pavan-K-2007/cchd-dual-algorithm-screening-engine`.

---

## Open Issues / Pending Decisions

- Awaiting user review and approval of **Phase 3 (Logic and FSM Design)** before proceeding to **Phase 4 (Verilog HDL Implementation)**.
- No Verilog code has been written yet per strict phase execution order.
