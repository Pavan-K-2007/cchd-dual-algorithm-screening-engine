# Phase 3: Digital Logic & Finite State Machine (FSM) Design

## Dual-Algorithm Critical Congenital Heart Disease (CCHD) Pulse-Oximetry Screening Engine

> **Academic Disclaimer:** This design is an undergraduate **Analysis and Design of Digital Circuits (ADDC)** hardware design document. It is **not** a clinically validated medical device.

---

## 1. Combinational Logic Design (Gate-Level Derivations)

### 1.1 Input Range Validator (`input_interface` — $X > 100$)

An SpO₂ reading is represented as a 7-bit unsigned binary number $X = b_6 b_5 b_4 b_3 b_2 b_1 b_0$ ($0\text{--}127$). Valid values are $0\text{--}100$, where $100_{10} = 110\_0100_2$.

An input is **invalid** ($X > 100$) iff:
- $112 \le X \le 127$: $b_6 b_5 b_4 = 111$
- $104 \le X \le 111$: $b_6 b_5 \overline{b_4} b_3 = 1101$
- $101 \le X \le 103$: $b_6 b_5 \overline{b_4}\,\overline{b_3} b_2 (b_1 + b_0) = 1$

Applying Boolean absorption ($A + \overline{A}B = A + B$) yields the minimized Sum-of-Products / factored gate equation:

$$X_{>100} = b_6 \cdot b_5 \cdot \Big(b_4 + b_3 + b_2(b_1 + b_0)\Big)$$

For both measurement channels:

$$\text{INVALID\_INPUT} = \text{RH}_{>100} + \text{FOOT}_{>100}$$

#### Verification Table (Boundary Values)

| Decimal $X$ | Binary $b_6 b_5 b_4 b_3 b_2 b_1 b_0$ | $b_6 b_5$ | $b_4 + b_3 + b_2(b_1+b_0)$ | $X_{>100}$ | Status |
|---|---|---|---|---|---|
| 99 | `110_0011` | 1 | `0 + 0 + 0(1)` = 0 | **0** | Valid |
| 100 | `110_0100` | 1 | `0 + 0 + 1(0)` = 0 | **0** | Valid (Max) |
| 101 | `110_0101` | 1 | `0 + 0 + 1(1)` = 1 | **1** | **Invalid** |
| 104 | `110_1000` | 1 | `0 + 1 + 0` = 1 | **1** | **Invalid** |
| 112 | `111_0000` | 1 | `1 + 0 + 0` = 1 | **1** | **Invalid** |
| 127 | `111_1111` | 1 | `1 + 1 + 1` = 1 | **1** | **Invalid** |

---

### 1.2 Absolute Difference Calculator (`spo2_difference` — $D = |R - F|$)

#### Hardware Architecture
To compute $D = |R - F|$ for unsigned 7-bit operands $R[6:0]$ and $F[6:0]$ without overflow:
1. A **7-bit Ripple-Carry Subtractor** computes $R - F$ via two's complement addition: $S_{RF} = R + \overline{F} + 1$.
   - The carry-out bit $C_7 = 1 \iff R \ge F$ (no borrow).
2. A second **7-bit Ripple-Carry Subtractor** computes $S_{FR} = F + \overline{R} + 1$.
3. A **7-bit 2:1 Multiplexer** controlled by $C_7$ (`rh_ge_foot`) selects the non-negative magnitude:

$$D[i] = C_7 \cdot S_{RF}[i] + \overline{C_7} \cdot S_{FR}[i], \quad i \in \{0,1,\dots,6\}$$

#### 1-Bit Full Subtractor Truth Table & Equations (Building Block)

| $A_i$ | $B_i$ | $B_{in}$ | Diff $d_i$ | Borrow $B_{out}$ |
|---|---|---|---|---|
| 0 | 0 | 0 | 0 | 0 |
| 0 | 0 | 1 | 1 | 1 |
| 0 | 1 | 0 | 1 | 1 |
| 0 | 1 | 1 | 0 | 1 |
| 1 | 0 | 0 | 1 | 0 |
| 1 | 0 | 1 | 0 | 0 |
| 1 | 1 | 0 | 0 | 0 |
| 1 | 1 | 1 | 1 | 1 |

$$d_i = A_i \oplus B_i \oplus B_{in}$$
$$B_{out} = \overline{A_i} B_i + \overline{(A_i \oplus B_i)} B_{in}$$

#### Gate-Level Block Diagram

```text
RH_SPO2[6:0]   ---+---[ 7-bit Subtractor 1: R - F ]--- S_RF[6:0] ---+
                  |        | (Borrow' = C7 = R>=F)                  |  +----------+
                  |        +----------------------------------------|->| 7-bit    |---> DIFF[6:0]
                  |                                                 |  | 2:1 MUX  |
FOOT_SPO2[6:0] ---+---[ 7-bit Subtractor 2: F - R ]--- S_FR[6:0] ---+  +----------+
```

---

### 1.3 Threshold Comparator Unit (`threshold_comparator`)

All clinical thresholds are constants in 7-bit unsigned binary:
- $90_{10} = \text{7'b101\_1010}$
- $95_{10} = \text{7'b101\_1111}$
- $3_{10}  = \text{7'b000\_0011}$

#### Minimized Boolean Equations (Per 7-Bit Input $X = b_6 b_5 b_4 b_3 b_2 b_1 b_0$ and $D = d_6\dots d_0$)

1. **Threshold $X \ge 95$ and $X < 95$:**
   - $X \ge 96 \implies b_6 b_5 = 11$; $X = 95 \implies b_6 \overline{b_5} b_4 b_3 b_2 b_1 b_0$.
   - Factored & simplified:
     $$X_{\ge 95} = b_6 \cdot (b_5 + b_4 b_3 b_2 b_1 b_0)$$
     $$X_{< 95} = \overline{X_{\ge 95}}$$

2. **Threshold $X \ge 90$ and $X < 90$:**
   - $X \ge 96 \implies b_6 b_5$; $92\text{--}95 \implies b_6 b_4 b_3 b_2$; $90\text{--}91 \implies b_6 b_4 b_3 b_1$.
   - Factored & simplified:
     $$X_{\ge 90} = b_6 \cdot \big(b_5 + b_4 b_3 (b_2 + b_1)\big)$$
     $$X_{< 90} = \overline{X_{\ge 90}} = \overline{b_6} + \overline{b_5}\big(\overline{b_4} + \overline{b_3} + \overline{b_2}\,\overline{b_1}\big)$$

3. **Difference Threshold $D > 3$ and $D \le 3$:**
   - Since $3_{10} = 000\_0011_2$, $D > 3$ iff at least one of the upper 5 bits is `1`:
     $$D_{>3} = d_6 + d_5 + d_4 + d_3 + d_2$$
     $$D_{\le 3} = \overline{D_{>3}} = \overline{d_6}\,\overline{d_5}\,\overline{d_4}\,\overline{d_3}\,\overline{d_2}$$

#### Boundary Verification Table

| Value | Binary | $X_{<90}$ | $X_{<95}$ | $X_{\ge 95}$ | | Diff $D$ | Binary | $D_{>3}$ | $D_{\le 3}$ |
|---|---|---|---|---|---|---|---|---|---|
| 89 | `101_1001` | **1** | 1 | 0 | | 0 | `000_0000` | 0 | **1** |
| 90 | `101_1010` | **0** | 1 | 0 | | 3 | `000_0011` | 0 | **1** |
| 94 | `101_1110` | 0 | **1** | **0** | | 4 | `000_0100` | **1** | 0 |
| 95 | `101_1111` | 0 | **0** | **1** | | 10 | `000_1010` | **1** | 0 |
| 100 | `110_0100` | 0 | 0 | **1** | | — | — | — | — |

---

### 1.4 Independent Decision Logic (Algorithm 1 vs. Algorithm 2)

Let the comparator flags be:
- $L_R = \text{rh\_lt\_90}$, $L_F = \text{foot\_lt\_90}$
- $H_R = \text{rh\_ge\_95}$, $H_F = \text{foot\_ge\_95}$
- $E_D = \text{diff\_le\_3}$ (so $\overline{E_D} = \text{diff\_gt\_3}$)

#### Algorithm 1 (2011 AAP) — Combinational Decision Equations
$$F_{\text{imm},1} = L_R + L_F$$
$$P_1 = \overline{F_{\text{imm},1}} \cdot (H_R + H_F) \cdot E_D$$
$$T_1 = \overline{F_{\text{imm},1}} \cdot \overline{P_1} = \overline{L_R}\,\overline{L_F} \cdot \big(\overline{H_R}\,\overline{H_F} + \overline{E_D}\big)$$

#### Algorithm 2 (2025 AAP) — Combinational Decision Equations
$$F_{\text{imm},2} = L_R + L_F$$
$$P_2 = \overline{F_{\text{imm},2}} \cdot (H_R \cdot H_F) \cdot E_D$$
$$T_2 = \overline{F_{\text{imm},2}} \cdot \overline{P_2} = \overline{L_R}\,\overline{L_F} \cdot \big(\overline{H_R} + \overline{H_F} + \overline{E_D}\big)$$

> **Key Gate-Level Hardware Distinction:**
> In the PASS path, Algorithm 1 combines $(H_R, H_F)$ through an **OR gate** ($H_R + H_F$), whereas Algorithm 2 combines them through an **AND gate** ($H_R \cdot H_F$). Both engines instantiate their own completely separate gates.

#### Combined Decision Truth Table (Valid Region where $L_R = 0, L_F = 0$)

| $H_R$ | $H_F$ | $E_D$ | Alg 1 ($P_1, T_1$) | Alg 2 ($P_2, T_2$) | Comparison |
|---|---|---|---|---|---|
| 0 | 0 | 0 | `0, 1` (**RETEST**) | `0, 1` (**RETEST**) | Match |
| 0 | 0 | 1 | `0, 1` (**RETEST**) | `0, 1` (**RETEST**) | Match |
| 0 | 1 | 0 | `0, 1` (**RETEST**) | `0, 1` (**RETEST**) | Match |
| 0 | 1 | 1 | `1, 0` (**PASS**) | `0, 1` (**RETEST**) | **DIVERGE** |
| 1 | 0 | 0 | `0, 1` (**RETEST**) | `0, 1` (**RETEST**) | Match |
| 1 | 0 | 1 | `1, 0` (**PASS**) | `0, 1` (**RETEST**) | **DIVERGE** |
| 1 | 1 | 0 | `0, 1` (**RETEST**) | `0, 1` (**RETEST**) | Match |
| 1 | 1 | 1 | `1, 0` (**PASS**) | `1, 0` (**PASS**) | Match |

*(Whenever $L_R = 1$ or $L_F = 1$, both engines unconditionally assert $F_{\text{imm}} = 1 \implies \text{FAIL}$.)*

---

### 1.5 Comparison Unit (`comparison_unit`) Logic

Let $A_1[1:0] = \text{ALG1\_RESULT}$, $A_2[1:0] = \text{ALG2\_RESULT}$ (`00`=NONE, `01`=PASS, `10`=RETEST, `11`=FAIL), and:

$$\text{DUAL\_MODE} = (\text{MODE} == \text{2'b00}) + (\text{MODE} == \text{2'b11}) = \overline{M_1 \oplus M_0}$$
$$\text{COMP\_VALID} = \text{DUAL\_MODE} \cdot \overline{\text{SYS\_ERROR}} \cdot (A_{1,1} + A_{1,0}) \cdot (A_{2,1} + A_{2,0})$$

| $A_1[1:0]$ | $A_2[1:0]$ | `BOTH_PASS` | `BOTH_FAIL` | `BOTH_RETEST` | `OUTCOME_DIFF` |
|---|---|---|---|---|---|
| `01` (PASS) | `01` (PASS) | **1** | 0 | 0 | 0 |
| `10` (RETEST) | `10` (RETEST) | 0 | 0 | **1** | 0 |
| `11` (FAIL) | `11` (FAIL) | 0 | **1** | 0 | 0 |
| Any $A_1 \ne A_2$ (both $\ne 00$) | | 0 | 0 | 0 | **1** |
| Either `00` / Single Mode / Error | | 0 | 0 | 0 | 0 |

Boolean equations (gated by `COMP_VALID`):
- $\text{BOTH\_PASS} = \text{COMP\_VALID} \cdot (\overline{A_{1,1}} A_{1,0}) \cdot (\overline{A_{2,1}} A_{2,0})$
- $\text{BOTH\_RETEST} = \text{COMP\_VALID} \cdot (A_{1,1} \overline{A_{1,0}}) \cdot (A_{2,1} \overline{A_{2,0}})$
- $\text{BOTH\_FAIL} = \text{COMP\_VALID} \cdot (A_{1,1} A_{1,0}) \cdot (A_{2,1} A_{2,0})$
- $\text{OUTCOME\_DIFF} = \text{COMP\_VALID} \cdot \big((A_{1,1} \oplus A_{2,1}) + (A_{1,0} \oplus A_{2,0})\big)$

---

### 1.6 Output Decoder (`output_decoder`) Truth Tables

#### 2-to-3 Status LED Decoder (Per Engine, Gated by $\overline{\text{ERROR}}$)

| `RESULT[1:0]` | `ERROR` | `LED[2]` (FAIL) | `LED[1]` (RETEST) | `LED[0]` (PASS) |
|---|---|---|---|---|
| `00` (NONE) | 0 | 0 | 0 | 0 |
| `01` (PASS) | 0 | 0 | 0 | **1** |
| `10` (RETEST) | 0 | 0 | **1** | 0 |
| `11` (FAIL) | 0 | **1** | 0 | 0 |
| `XX` | 1 | 0 | 0 | 0 |

- $\text{LED[0]} = \overline{\text{ERR}} \cdot \overline{R_1} R_0$, $\quad \text{LED[1]} = \overline{\text{ERR}} \cdot R_1 \overline{R_0}$, $\quad \text{LED[2]} = \overline{\text{ERR}} \cdot R_1 R_0$.

#### 7-Segment Active-Low Cathode Decoder (`{g,f,e,d,c,b,a}`) for BCD Digits `0–9`
Standard common-anode (active-low) 7-segment table (compatible with Basys 3 / Nexys A7):
`0`: `7'b1000000`, `1`: `7'b1111001`, `2`: `7'b0100100`, `3`: `7'b0110000`, `4`: `7'b0011001`, `5`: `7'b0010010`, `6`: `7'b0000010`, `7`: `7'b1111000`, `8`: `7'b0000000`, `9`: `7'b0010000`, `E` (error): `7'b0000110`.

---

## 2. Finite State Machine (FSM) Design

### 2.1 State Encoding & FSM Classification

Both Algorithm 1 (`algorithm_2011`) and Algorithm 2 (`algorithm_updated`) are designed as **Moore Finite State Machines** (all outputs — `result`, `need_retest`, `done`, `error_out` — depend solely on the current state, preventing combinational glitches on downstream logic and display LEDs).

**4-Bit Binary State Encoding** (chosen over 9-bit one-hot to keep flip-flop count minimal and make state codes directly readable in simulation waveforms and 3rd-semester ADDC state tables):

| State Name | Binary Code (`Q3 Q2 Q1 Q0`) | Decimal | Moore Outputs (`result`, `need_retest`, `done`, `error`) |
|---|---|---|---|
| `IDLE` | `0000` | 0 | `NONE (00)`, `0`, `0`, `0` |
| `INPUT_CAPTURE` | `0001` | 1 | `NONE (00)`, `0`, `0`, `0` |
| `INITIAL_EVALUATION` | `0010` | 2 | `NONE (00)`, `0`, `0`, `0` |
| `RETEST_REQUIRED` | `0011` | 3 | `RETEST (10)`, `1`, `0`, `0` |
| `RETEST_CAPTURE` | `0100` | 4 | `RETEST (10)`, `0`, `0`, `0` |
| `RETEST_EVALUATION` | `0101` | 5 | `RETEST (10)`, `0`, `0`, `0` |
| `SCREEN_PASS` | `0110` | 6 | `PASS (01)`, `0`, `1`, `0` |
| `SCREEN_FAIL` | `0111` | 7 | `FAIL (11)`, `0`, `1`, `0` |
| `ERROR` | `1000` | 8 | `NONE (00)`, `0`, `1`, `1` |

*(Unused codes `1001`–`1111` safely default back to `IDLE` in next-state logic to guarantee self-recovery and prevent latch inference.)*

---

### 2.2 Algorithm 1 (2011 AAP) FSM — `MAX_RETESTS = 2`

#### State Transition Diagram

```mermaid
stateDiagram-v2
    [*] --> IDLE : RESET
    IDLE --> INPUT_CAPTURE : session_start & engine_en
    INPUT_CAPTURE --> INITIAL_EVALUATION : eval_strobe & !sys_error
    INPUT_CAPTURE --> ERROR : sys_error

    INITIAL_EVALUATION --> SCREEN_FAIL : imm_fail_1
    INITIAL_EVALUATION --> SCREEN_PASS : pass_1
    INITIAL_EVALUATION --> RETEST_REQUIRED : retest_1 (meas_cnt=1, retest_cnt=0)

    RETEST_REQUIRED --> RETEST_CAPTURE : retest_ready (timer_done)
    RETEST_CAPTURE --> RETEST_EVALUATION : eval_strobe & !sys_error
    RETEST_CAPTURE --> ERROR : sys_error

    RETEST_EVALUATION --> SCREEN_FAIL : imm_fail_1
    RETEST_EVALUATION --> SCREEN_PASS : pass_1
    RETEST_EVALUATION --> RETEST_REQUIRED : retest_1 & (retest_cnt < 2)
    RETEST_EVALUATION --> SCREEN_FAIL : retest_1 & (retest_cnt == 2)

    SCREEN_PASS --> INPUT_CAPTURE : session_start & engine_en
    SCREEN_FAIL --> INPUT_CAPTURE : session_start & engine_en
    ERROR --> INPUT_CAPTURE : session_start & engine_en
    SCREEN_PASS --> IDLE : session_start & !engine_en
    SCREEN_FAIL --> IDLE : session_start & !engine_en
    ERROR --> IDLE : session_start & !engine_en
```

#### Algorithm 1 State Transition Table

| Current State | Condition | Next State | Counter Action (on Clock Edge) |
|---|---|---|---|
| `IDLE` | `session_start & engine_en` | `INPUT_CAPTURE` | `retest_cnt <= 0`, `meas_cnt <= 0` |
| `INPUT_CAPTURE` | `sys_error` | `ERROR` | Hold |
| `INPUT_CAPTURE` | `eval_strobe & !sys_error` | `INITIAL_EVALUATION` | `meas_cnt <= 2'd1` |
| `INITIAL_EVALUATION` | `imm_fail_1` | `SCREEN_FAIL` | Hold |
| `INITIAL_EVALUATION` | `pass_1` | `SCREEN_PASS` | Hold |
| `INITIAL_EVALUATION` | `retest_1` | `RETEST_REQUIRED` | Hold (`retest_cnt` remains `0`) |
| `RETEST_REQUIRED` | `retest_ready` (`timer_done`) | `RETEST_CAPTURE` | Hold |
| `RETEST_CAPTURE` | `sys_error` | `ERROR` | Hold |
| `RETEST_CAPTURE` | `eval_strobe & !sys_error` | `RETEST_EVALUATION` | `retest_cnt <= retest_cnt + 1`, `meas_cnt <= meas_cnt + 1` |
| `RETEST_EVALUATION` | `imm_fail_1` | `SCREEN_FAIL` | Hold |
| `RETEST_EVALUATION` | `pass_1` | `SCREEN_PASS` | Hold |
| `RETEST_EVALUATION` | `retest_1 & (retest_cnt < 2)` | `RETEST_REQUIRED` | Hold (`retest_cnt == 1` → allows Retest 2) |
| `RETEST_EVALUATION` | `retest_1 & (retest_cnt == 2)` | `SCREEN_FAIL` | Hold (2 retests exhausted → Final FAIL) |
| `SCREEN_PASS` / `SCREEN_FAIL` / `ERROR` | `session_start & engine_en` | `INPUT_CAPTURE` | `retest_cnt <= 0`, `meas_cnt <= 0` |
| `SCREEN_PASS` / `SCREEN_FAIL` / `ERROR` | `session_start & !engine_en` | `IDLE` | `retest_cnt <= 0`, `meas_cnt <= 0` |
| *Any terminal state* | `!session_start` | *Stay locked* | Ignore further `eval_strobe` / `retest_ready` |

---

### 2.3 Algorithm 2 (2025 AAP) FSM — `MAX_RETESTS = 1`

#### State Transition Diagram

```mermaid
stateDiagram-v2
    [*] --> IDLE : RESET
    IDLE --> INPUT_CAPTURE : session_start & engine_en
    INPUT_CAPTURE --> INITIAL_EVALUATION : eval_strobe & !sys_error
    INPUT_CAPTURE --> ERROR : sys_error

    INITIAL_EVALUATION --> SCREEN_FAIL : imm_fail_2
    INITIAL_EVALUATION --> SCREEN_PASS : pass_2 (BOTH >= 95 & D <= 3)
    INITIAL_EVALUATION --> RETEST_REQUIRED : retest_2 (meas_cnt=1, retest_cnt=0)

    RETEST_REQUIRED --> RETEST_CAPTURE : retest_ready (timer_done)
    RETEST_CAPTURE --> RETEST_EVALUATION : eval_strobe & !sys_error
    RETEST_CAPTURE --> ERROR : sys_error

    RETEST_EVALUATION --> SCREEN_FAIL : imm_fail_2
    RETEST_EVALUATION --> SCREEN_PASS : pass_2
    RETEST_EVALUATION --> SCREEN_FAIL : retest_2 & (retest_cnt >= 1)

    SCREEN_PASS --> INPUT_CAPTURE : session_start & engine_en
    SCREEN_FAIL --> INPUT_CAPTURE : session_start & engine_en
    ERROR --> INPUT_CAPTURE : session_start & engine_en
    SCREEN_PASS --> IDLE : session_start & !engine_en
    SCREEN_FAIL --> IDLE : session_start & !engine_en
    ERROR --> IDLE : session_start & !engine_en
```

#### How the Retest Counter Controls the Difference Between the Two FSMs

- When `RETEST_CAPTURE` receives `eval_strobe` for the **1st retest**, both engines increment their own `retest_cnt` from `0` to `1` (`meas_cnt` becomes `2`) and enter `RETEST_EVALUATION`.
- If the 1st retest is still indeterminate:
  - **Algorithm 1 (2011):** Checks `retest_cnt < 2` (`1 < 2` is **TRUE**) → transitions back to `RETEST_REQUIRED` for a 2nd retest. Only on the 2nd retest (`retest_cnt == 2`) does an indeterminate result transition to `SCREEN_FAIL`.
  - **Algorithm 2 (2025):** Checks `retest_cnt < 1` (`1 < 1` is **FALSE**) → transitions immediately to `SCREEN_FAIL` (single retest exhausted).

---

### 2.4 Top-Level Control Unit FSM (`control_unit`)

Coordinates input capture, timer countdown, and multi-engine completion across 6 states (`SYS_STAGE[2:0]`):

| State (`SYS_STAGE`) | Description | Next-State Transitions |
|---|---|---|
| `3'd0` (`CTRL_IDLE`) | Waiting for `START` | `START` → `CTRL_WAIT_SAMPLE` (latches `MODE`, pulses `session_start`, clears errors) |
| `3'd1` (`CTRL_WAIT_SAMPLE`) | Asserts `READY_FOR_SAMPLE`; waits for `SAMPLE_VALID` | `SAMPLE_VALID` → asserts `capture_en` → `CTRL_EVAL` |
| `3'd2` (`CTRL_EVAL`) | Waits 1 cycle for `input_interface` (`sample_captured` / `input_error`) and 1 cycle for active engine evaluation | `input_error` → `CTRL_ERROR`; else after eval → `CTRL_CHECK` |
| `3'd3` (`CTRL_CHECK`) | Inspects `alg1_need_retest`, `alg2_need_retest`, `alg1_done`, `alg2_done` | Any active engine needs retest → pulses `timer_start` → `CTRL_WAIT_TIMER`; else all active engines done → `CTRL_DONE` |
| `3'd4` (`CTRL_WAIT_TIMER`) | Asserts `WAITING_RETEST`; waits for `timer_done` from `timer_counter` | `timer_done` → `CTRL_WAIT_SAMPLE` (opens capture window for next retest) |
| `3'd5` (`CTRL_DONE`) | Asserts `SESSION_DONE`; locks final outcomes | `START` → `CTRL_WAIT_SAMPLE` (new session) |
| `3'd6` (`CTRL_ERROR`) | Asserts `ERROR_FLAG`; halts screening safely | `START` → `CTRL_WAIT_SAMPLE` (clears error, starts fresh session) |

---

### 2.5 Simulated Retest Timer vs. Real-World Clinical Timing

| Aspect | Real-World Clinical Protocol | Hardware Simulation Model (`timer_counter.v`) |
|---|---|---|
| **Retest Interval** | **1 hour (3,600 seconds)** | Parameterized `WAIT_CYCLES` (default `10` clock cycles in simulation) |
| **At 100 MHz FPGA Clock** | $3.6 \times 10^{11}$ cycles (39-bit counter) | Configurable via `parameter WAIT_CYCLES` & `COUNTER_WIDTH` |
| **Purpose** | Allows newborn transitional circulation to stabilize | Verifies hardware wait-state gating, `WAITING_RETEST` flag, and timer-driven FSM transitions without multi-hour simulation runs |
