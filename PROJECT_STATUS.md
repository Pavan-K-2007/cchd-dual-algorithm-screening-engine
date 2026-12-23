# PROJECT_STATUS.md

**Project Title:** Dual-Algorithm Critical Congenital Heart Disease (CCHD) Pulse-Oximetry Screening Engine  
**Course:** Analysis and Design of Digital Circuits (ADDC) — 3rd Semester Undergraduate Engineering  
**Last Updated:** 2026-12-23  

---

## Phase Completion Tracker

| Phase | Description | Status | Deliverable |
|---|---|---|---|
| **Phase 1** | Research & Algorithm Specification | **APPROVED** | [PHASE1_ALGORITHM_SPECIFICATION.md](documentation/PHASE1_ALGORITHM_SPECIFICATION.md) |
| **Phase 2** | Digital Architecture | **COMPLETED — Awaiting User Approval** | [PHASE2_DIGITAL_ARCHITECTURE.md](documentation/PHASE2_DIGITAL_ARCHITECTURE.md) |
| **Phase 3** | Logic & FSM Design | Pending | Truth tables, Boolean equations, K-maps, comparator/subtractor schematics, FSM diagrams |
| **Phase 4** | Verilog HDL Implementation | Pending | Synthesizable Verilog-2001 RTL modules in `rtl/` |
| **Phase 5** | Simulation & Verification | Pending | Testbenches in `testbench/`, simulation logs, VCD waveforms |
| **Phase 6** | FPGA Implementation (Optional) | Pending (On Request) | Constraints, synthesis guide, Basys 3 / Nexys A7 mapping |
| **Phase 7** | Final Documentation | Pending | Full 24-section engineering report, diagrams, viva Q&A |

---

## Key Design Decisions Logged

1. **Algorithm 1 (2011 AAP — Kemper et al.):** PASS requires $\ge 95\%$ in **either** RH or Foot AND $|R - F| \le 3\%$; up to **2 retests** (3 total measurements) spaced by 1 hour.
2. **Algorithm 2 (2025 AAP — Oster et al.):** PASS requires $\ge 95\%$ in **both** RH and Foot AND $|R - F| \le 3\%$; **1 retest** only (2 total measurements) spaced by 1 hour.
3. **Engine Independence:** Both algorithm engines maintain completely separate decision logic, FSM state registers, retest counters, measurement counters, and output registers.
4. **Divergence-Safe Session Coordination:** When one engine reaches a terminal state (`PASS`/`FAIL`) while the other still requires a retest, the finished engine locks its result and ignores subsequent retest strobes while `control_unit` continues timing and capturing retests for the active engine.
5. **Input Validation:** Unsigned 7-bit representation ($0\text{--}100$); any value $> 100$ (`7'd101`–`7'd127`) triggers `input_error`, prevents updating valid SpO₂ registers, and transitions active engines to `ERROR`.
6. **Synchronous Active-High Reset & Mode Latching:** `RESET` is synchronous active-high across all sequential modules; `MODE` is latched on `START` to prevent mid-session corruption.
7. **Timing Abstraction:** The 1-hour clinical retest interval is modeled via parameterized `timer_counter` (`WAIT_CYCLES = 10` default for simulation).

---

## Open Issues / Pending Decisions

- Awaiting user review and approval of **Phase 2 (Digital Architecture)** before proceeding to **Phase 3 (Logic and FSM Design)**.
- No Verilog code has been written yet per strict phase execution order.
