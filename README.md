# Dual-Algorithm Critical Congenital Heart Disease (CCHD) Pulse-Oximetry Screening Engine

> **Academic Disclaimer:** This project is an undergraduate **Analysis and Design of Digital Circuits (ADDC)** hardware design and Verilog HDL simulation project developed at **RV College of Engineering, Bengaluru** (III Semester, ACY 2026-27). It is **NOT** a clinically validated medical device and must **never** be used for medical diagnosis or patient-care decisions.

## Overview

A modular, synthesizable **Verilog-2001** digital screening engine that independently evaluates preductal (Right Hand) and postductal (Foot) 7-bit unsigned oxygen saturation ($\text{SpO}_2$) readings across two established clinical algorithms:

1. **Algorithm 1 — Original 2011 AAP Screening Algorithm** (Kemper et al., *Pediatrics* 2011):
   - PASS: $\ge 95\%$ in **either** right hand or foot **AND** $|R - F| \le 3\%$
   - Immediate FAIL: $< 90\%$ in either site
   - Up to **2 retests** (3 total measurements)
2. **Algorithm 2 — Updated 2025 AAP-Endorsed Screening Algorithm** (Oster et al., *Pediatrics* Jan 2025; CDC):
   - PASS: $\ge 95\%$ in **both** right hand and foot **AND** $|R - F| \le 3\%$
   - Immediate FAIL: $< 90\%$ in either site
   - **1 retest only** (2 total measurements)

## Verification Results (AMD Vivado 2026.1 XSim)

- `testbench/tb_algorithm_2011.v`: **10 / 10 PASSED**
- `testbench/tb_algorithm_updated.v`: **6 / 6 PASSED**
- `testbench/tb_cchd_top.v` (Categories A–F): **30 / 30 PASSED**
- **Total:** **46 / 46 PASSED, 0 FAILED**, zero RTL compiler warnings.

Run all simulations in one command:
```powershell
powershell -ExecutionPolicy Bypass -File simulation/run_vivado_sim.ps1
```

## Final RVCE Main EL Deliverables

- **Report (PDF):** [documentation/CCHD_Screening_Engine_EL_Report.pdf](documentation/CCHD_Screening_Engine_EL_Report.pdf)
- **Presentation (PPTX):** [documentation/CCHD_Screening_Engine_EL_Presentation.pptx](documentation/CCHD_Screening_Engine_EL_Presentation.pptx)
- **A2 Poster (PDF):** [documentation/CCHD_Screening_Engine_EL_Poster_A2.pdf](documentation/CCHD_Screening_Engine_EL_Poster_A2.pdf)
- **Viva Q&A & Demo Guide:** [documentation/VIVA_QA_AND_DEMO_GUIDE.md](documentation/VIVA_QA_AND_DEMO_GUIDE.md)
- **Project Status & Traceability:** [PROJECT_STATUS.md](PROJECT_STATUS.md) | [REQUIREMENTS_TRACEABILITY.md](REQUIREMENTS_TRACEABILITY.md)
