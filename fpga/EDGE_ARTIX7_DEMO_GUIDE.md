# EDGE Artix-7 (`XC7A35T-1FTG256`) Live Hardware Demo Guide

## 1. Quick-Start: Connect & Program the Board
1. Connect the **EDGE Artix-7** board to your laptop via the **USB PROG / UART** port (top-left USB connector) and flip the power switch **ON**.
2. Program the FPGA in one command:
   ```powershell
   & "C:\AMDDesignTools\2026.1\Vivado\bin\vivado.bat" -mode batch -nojournal -nolog -source fpga/program_fpga.tcl
   ```
   *(Or in Vivado GUI: **Flow Navigator → Open Hardware Manager → Open Target → Auto Connect → Program Device** → select `fpga/cchd_fpga_top.bit`.)*

---

## 2. Physical Controls & Indicators on EDGE Artix-7

### Slide Switches (`SW[15:0]`, Right-to-Left `SW3` → `SW18`)
- **`SW[6:0]` (Rightmost 7 switches):** `FOOT_SPO2` (7-bit unsigned binary, `0–100`)
- **`SW[13:7]` (Middle 7 switches):** `RH_SPO2` (7-bit unsigned binary, `0–100`)
- **`SW[15:14]` (Leftmost 2 switches):** `MODE[1:0]` (`00` = Dual Comparison, `01` = Alg 1 Only, `10` = Alg 2 Only)

### Push Buttons (`BUTTONS` Cluster on Right)
- **Center (`M14`, `SW22`):** `BTN_START` — Start / restart a screening session
- **Top (`K13`, `SW21`):** `BTN_SAMPLE` — Capture `RH_SPO2` and `FOOT_SPO2` (`SAMPLE_VALID`)
- **Bottom (`L14`, `SW23`):** `BTN_RESET` — Reset all FSMs and counters to `IDLE`
- **Right (`L13`, `SW20`):** `BTN_DISP` — **Hold** to preview live decimal `RH` & `FOOT` on the 4-digit 7-segment display; **release** to show `[Alg1_Retest].[Alg2_Retest][DIFF_Tens][DIFF_Ones]`

### 16 LEDs (`LED[15:0]`, Right-to-Left `D3` → `D18`)
| LED | Pin | Meaning |
|---|---|---|
| `LED[0..2]` | `J3, H3, J1` | **Alg 1 (2011 AAP):** `LED[0]=PASS`, `LED[1]=RETEST`, `LED[2]=FAIL` |
| `LED[3..5]` | `K1, L3, L2` | **Alg 2 (2025 AAP):** `LED[3]=PASS`, `LED[4]=RETEST`, `LED[5]=FAIL` |
| `LED[6]` | `K3` | `BOTH_PASS` |
| `LED[7]` | `K2` | `BOTH_RETEST` |
| `LED[8]` | `K5` | `BOTH_FAIL` |
| `LED[9]` | `P6` | **`OUTCOME_DIFF`** (lights up whenever 2011 & 2025 disagree!) |
| `LED[10]` | `R7` | `READY_FOR_SAMPLE` (press `BTN_SAMPLE`) |
| `LED[11]` | `R8` | `WAITING_RETEST` (2-second real-time simulated 1-hr wait) |
| `LED[12]` | `T5` | `SESSION_DONE` |
| `LED[13]` | `R5` | `ERROR_FLAG` (invalid SpO₂ `> 100`) |
| `LED[15:14]` | `T9, T10` | Active `MODE[1:0]` echo |

---

## 3. Live Demo Cheat-Sheet (Binary Switch Patterns)

| Demo Case | Decimal (RH, FOOT) | `SW[13:7]` (RH) | `SW[6:0]` (FOOT) | Expected LEDs & 7-Seg |
|---|---|---|---|---|
| **Clear PASS** | `98, 97` | `1100010` | `1100001` | `LED[0]` (A1 PASS), `LED[3]` (A2 PASS), `LED[6]` (`BOTH_PASS`), 7-seg `00.01` |
| **Immediate FAIL** | `89, 98` | `1011001` | `1100010` | `LED[2]` (A1 FAIL), `LED[5]` (A2 FAIL), `LED[8]` (`BOTH_FAIL`), 7-seg `00.09` |
| **Combinational Divergence** | `94, 96` | `1011110` | `1100000` | `LED[0]` (A1 **PASS**), `LED[4]` (A2 **RETEST**), **`LED[9]` (`OUTCOME_DIFF`)**, 2s timer (`LED[11]`), 7-seg `00.02` |
| **Sequential Divergence** | `93, 93` → `92, 92` → `96, 96` | `1011101` → `1011100` → `1100000` | same | After 2nd sample: A1=`RETEST`, A2=`FAIL`, **`LED[9]` (`OUTCOME_DIFF`)**; after 3rd sample: A1=`PASS`, A2 locked `FAIL`, 7-seg `21.00` |
| **Invalid Input (>100)** | `101, 96` | `1100101` | `1100000` | **`LED[13]` (`ERROR_FLAG`)**, result LEDs OFF, 7-seg `00.EE` |
