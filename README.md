# Dual-Algorithm Critical Congenital Heart Disease (CCHD) Pulse-Oximetry Screening Engine

> **Academic Disclaimer:** This project is an undergraduate **Analysis and Design of Digital Circuits (ADDC)** hardware design and Verilog HDL simulation project. It is **NOT** a clinically validated medical device and must **never** be used for medical diagnosis or patient-care decisions.

## Overview

A hardware-oriented digital circuit engine implemented in synthesizable **Verilog-2001** that evaluates preductal (Right Hand) and postductal (Foot) 7-bit unsigned oxygen saturation ($\text{SpO}_2$) measurements simultaneously across two independent clinical screening algorithms:

1. **Algorithm 1 — Original 2011 AAP Screening Algorithm** (Kemper et al., *Pediatrics* 2011):
   - PASS: $\ge 95\%$ in **either** right hand or foot **AND** $|R - F| \le 3\%$
   - Immediate FAIL: $< 90\%$ in either site
   - Up to **2 retests** (3 total measurements)
2. **Algorithm 2 — Updated 2025 AAP-Endorsed Screening Algorithm** (Oster et al., *Pediatrics* Jan 2025; CDC):
   - PASS: $\ge 95\%$ in **both** right hand and foot **AND** $|R - F| \le 3\%$
   - Immediate FAIL: $< 90\%$ in either site
   - **1 retest only** (2 total measurements)

Both engines use completely independent decision logic, Finite State Machines (FSMs), retest/measurement counters, and output registers, with a dedicated hardware comparison unit highlighting agreement and divergence.

## Repository Structure

```text
ADDC_PBL/
├── documentation/          # Phase-by-phase engineering design documents
├── rtl/                    # Synthesizable Verilog-2001 modules (Phase 4)
├── testbench/              # Unit & top-level testbenches (Phase 5)
├── simulation/             # Simulation scripts & results (Phase 5)
├── diagrams/               # Circuit, block, and FSM diagrams
├── PROJECT_STATUS.md       # Phase tracker and design decisions
└── REQUIREMENTS_TRACEABILITY.md
```

## Development Progress

See [PROJECT_STATUS.md](PROJECT_STATUS.md) and [REQUIREMENTS_TRACEABILITY.md](REQUIREMENTS_TRACEABILITY.md) for live phase tracking.
