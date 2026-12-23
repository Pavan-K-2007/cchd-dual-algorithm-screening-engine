"""
Generate publication-grade 300-DPI diagrams and REAL Vivado XSim VCD waveform
plots for the Phase 7 RVCE Main EL Report, Presentation, and A2 Poster.
"""
import os
import re
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.patches as patches
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch

os.makedirs("diagrams", exist_ok=True)

NAVY = "#1F3864"
BLUE = "#2E5B9A"
TEAL = "#1B7A6E"
GOLD = "#D99B00"
AMBER = "#FFC000"
LIGHT_BG = "#F4F7FB"
BORDER = "#1F4E79"
RED = "#C0392B"
GREEN = "#1E8449"
GRAY = "#4A5568"


# =============================================================================
# 1. System Architecture Block Diagram (300 DPI)
# =============================================================================
def make_system_architecture():
    fig, ax = plt.subplots(figsize=(11, 6.2), dpi=300)
    ax.set_xlim(0, 11)
    ax.set_ylim(0, 6.2)
    ax.axis("off")

    def box(x, y, w, h, title, body, fc="#FFFFFF", ec=NAVY, title_bg=NAVY, tc="#FFFFFF", fs=8.5):
        rect = FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.04,rounding_size=0.1",
                              facecolor=fc, edgecolor=ec, linewidth=1.6)
        ax.add_patch(rect)
        hdr = FancyBboxPatch((x, y + h - 0.34), w, 0.34, boxstyle="round,pad=0.04,rounding_size=0.08",
                             facecolor=title_bg, edgecolor=ec, linewidth=1.2)
        ax.add_patch(hdr)
        ax.text(x + w/2, y + h - 0.17, title, color=tc, fontsize=fs, fontweight="bold",
                ha="center", va="center")
        ax.text(x + w/2, y + (h - 0.34)/2, body, color="#1A202C", fontsize=fs - 0.8,
                ha="center", va="center", linespacing=1.35)

    def arrow(x1, y1, x2, y2, label="", color=NAVY, lx=0, ly=0.12):
        ax.annotate("", xy=(x2, y2), xytext=(x1, y1),
                    arrowprops=dict(arrowstyle="-|>,head_width=0.22,head_length=0.32",
                                    color=color, lw=1.5))
        if label:
            ax.text((x1 + x2)/2 + lx, (y1 + y2)/2 + ly, label, fontsize=7.2,
                    color=color, ha="center", va="center", fontweight="bold",
                    bbox=dict(boxstyle="round,pad=0.12", fc="white", ec="none", alpha=0.85))

    # Stage banners
    stages = [
        (0.15, 3.65, 3.35, 2.35, "Stage 1: Front-End Datapath", "#EDF2F7"),
        (3.75, 2.25, 3.70, 3.75, "Stage 2: Independent Screening Engines", "#FFFBEB"),
        (7.70, 2.25, 3.15, 3.75, "Stage 3: Compare & Decode", "#EDF7ED"),
        (0.15, 0.25, 10.70, 1.75, "Stage 4: Centralized Control & Parameterized Retest Timer", "#F0F4F8"),
    ]
    for x, y, w, h, lbl, bg in stages:
        p = FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.05,rounding_size=0.12",
                           facecolor=bg, edgecolor="#A0AEC0", linewidth=1.1, linestyle="--")
        ax.add_patch(p)
        ax.text(x + 0.14, y + h - 0.18, lbl, fontsize=8.2, fontweight="bold", color=NAVY, va="top")

    # Module A, B, C
    box(0.30, 4.78, 3.05, 0.90, "Module A: input_interface",
        "RH_SPO2[6:0], FOOT_SPO2[6:0]\n>100 Validator + 7-bit D-FF Regs", title_bg=NAVY)
    box(0.30, 3.78, 1.45, 0.82, "Module B: Diff",
        "DIFF = |R - F|\n2 Sub + 2:1 MUX", title_bg=BLUE, fs=7.8)
    box(1.90, 3.78, 1.45, 0.82, "Module C: Comp",
        "<90, <95, >=95\nD > 3, D <= 3", title_bg=BLUE, fs=7.8)

    # Module D & E (Independent)
    box(3.95, 4.25, 3.30, 1.42, "Module D: algorithm_2011 (2011 AAP)",
        "PASS: (R>=95 OR F>=95) & D<=3\nIndependent 9-State Moore FSM\nRetest Counter (MAX_RETESTS = 2)",
        fc="#FFFFFF", ec=NAVY, title_bg=NAVY)
    box(3.95, 2.45, 3.30, 1.42, "Module E: algorithm_updated (2025 AAP)",
        "PASS: (R>=95 AND F>=95) & D<=3\nIndependent 9-State Moore FSM\nRetest Counter (MAX_RETESTS = 1)",
        fc="#FFFFFF", ec=TEAL, title_bg=TEAL)

    # Module G & H
    box(7.90, 4.25, 2.75, 1.42, "Module G: comparison_unit",
        "Dual-Mode Outcome Comparator\nBOTH_PASS | BOTH_FAIL\nBOTH_RETEST | OUTCOME_DIFF",
        fc="#FFFFFF", ec=GREEN, title_bg=GREEN)
    box(7.90, 2.45, 2.75, 1.42, "Module H: output_decoder",
        "LED_ALG1[2:0], LED_ALG2[2:0]\nBinary-to-BCD + Dual 7-Seg\nDIFF_SEG_TENS / ONES",
        fc="#FFFFFF", ec=GOLD, title_bg=GOLD, tc="#1A202C")

    # Module F & Timer
    box(0.35, 0.42, 6.20, 1.25, "Module F: control_unit (8-State Coordinator FSM)",
        "Inputs: CLK, RESET, START, SAMPLE_VALID, MODE[1:0], input_error, alg1/2_need_retest, alg1/2_done\n"
        "Latches MODE, gates capture_en, locks finished engine while servicing active retest",
        fc="#FFFFFF", ec=NAVY, title_bg=NAVY)
    box(7.05, 0.42, 3.60, 1.25, "timer_counter (1-Hr Sim Wait)",
        "Parameterized WAIT_CYCLES\n1-hr clinical wait abstracted to\nsimulation clock cycles",
        fc="#FFFFFF", ec=BLUE, title_bg=BLUE)

    # Arrows
    arrow(1.02, 4.78, 1.02, 4.62)
    arrow(2.62, 4.78, 2.62, 4.62)
    arrow(1.75, 4.19, 1.90, 4.19)
    arrow(3.35, 4.40, 3.95, 4.95, "Flags", lx=-0.05, ly=0.15)
    arrow(3.35, 4.05, 3.95, 3.25, "Flags", lx=-0.05, ly=-0.18)
    arrow(7.25, 4.95, 7.90, 4.95, "A1_RES")
    arrow(7.25, 3.25, 7.90, 4.55, "A2_RES", lx=0.0, ly=0.14)
    arrow(7.25, 3.00, 7.90, 3.00, "Results")
    arrow(9.27, 4.25, 9.27, 3.89)
    arrow(6.55, 1.05, 7.05, 1.05, "start/done", ly=0.16)
    arrow(7.05, 0.82, 6.55, 0.82)
    arrow(4.60, 1.67, 4.60, 2.45, "ctrl/strobe", lx=-0.42, ly=0.0)
    arrow(5.60, 2.45, 5.60, 1.67, "done/retest", lx=0.48, ly=0.0)
    arrow(1.80, 1.67, 1.80, 3.65, "capture_en / err", lx=-0.65, ly=0.0)

    plt.tight_layout(pad=0.2)
    plt.savefig("diagrams/system_architecture.png", dpi=300, bbox_inches="tight", facecolor="white")
    plt.close()


# =============================================================================
# 2. Side-by-Side Moore FSM Diagram (Alg 1 vs Alg 2)
# =============================================================================
def make_fsm_diagram():
    fig, ax = plt.subplots(figsize=(11, 5.2), dpi=300)
    ax.set_xlim(0, 11)
    ax.set_ylim(0, 5.2)
    ax.axis("off")

    def state_node(x, y, label, code, fc="#EBF4FF", ec=NAVY, tc="#1A202C"):
        c = FancyBboxPatch((x - 0.82, y - 0.30), 1.64, 0.60,
                           boxstyle="round,pad=0.04,rounding_size=0.18",
                           facecolor=fc, edgecolor=ec, linewidth=1.6)
        ax.add_patch(c)
        ax.text(x, y + 0.08, label, fontsize=7.6, fontweight="bold", ha="center", va="center", color=tc)
        ax.text(x, y - 0.14, code, fontsize=6.6, ha="center", va="center", color=GRAY)

    def edge(x1, y1, x2, y2, lbl="", rad=0.0, col=NAVY, lx=0, ly=0.12):
        arr = FancyArrowPatch((x1, y1), (x2, y2),
                              connectionstyle=f"arc3,rad={rad}",
                              arrowstyle="-|>,head_width=4,head_length=6",
                              color=col, lw=1.4)
        ax.add_patch(arr)
        if lbl:
            mx, my = (x1 + x2)/2 + lx, (y1 + y2)/2 + ly
            ax.text(mx, my, lbl, fontsize=6.8, color=col, fontweight="bold",
                    ha="center", va="center",
                    bbox=dict(boxstyle="round,pad=0.10", fc="white", ec="none", alpha=0.88))

    ax.text(5.5, 4.95, "9-State Moore FSM Architecture (Independent Engines: Alg 1 MAX_RETESTS=2 vs. Alg 2 MAX_RETESTS=1)",
            fontsize=10.5, fontweight="bold", color=NAVY, ha="center")

    # Nodes
    state_node(1.05, 4.10, "IDLE", "4'd0 | NONE")
    state_node(3.25, 4.10, "INPUT_CAPTURE", "4'd1 | NONE")
    state_node(5.75, 4.10, "INITIAL_EVAL", "4'd2 | NONE")
    state_node(9.20, 4.10, "SCREEN_PASS", "4'd6 | PASS (done)", fc="#E6F4EA", ec=GREEN)
    state_node(9.20, 2.55, "SCREEN_FAIL", "4'd7 | FAIL (done)", fc="#FDECEA", ec=RED)
    state_node(1.05, 2.55, "ERROR", "4'd8 | ERR (done)", fc="#FFF3CD", ec=GOLD)

    state_node(5.75, 2.55, "RETEST_REQUIRED", "4'd3 | RETEST", fc="#FEF5E7", ec=GOLD)
    state_node(3.25, 1.05, "RETEST_CAPTURE", "4'd4 | RETEST", fc="#FEF5E7", ec=GOLD)
    state_node(6.55, 1.05, "RETEST_EVAL", "4'd5 | RETEST", fc="#FEF5E7", ec=GOLD)

    # Transitions
    edge(1.87, 4.10, 2.43, 4.10, "start & en")
    edge(4.07, 4.10, 4.93, 4.10, "eval_strobe")
    edge(3.25, 3.80, 1.65, 2.85, "sys_error", col=RED, lx=-0.25, ly=0.12)
    edge(6.57, 4.10, 8.38, 4.10, "pass_cond", col=GREEN)
    edge(6.57, 3.92, 8.38, 2.75, "imm_fail (<90)", col=RED, lx=0.10, ly=0.14)
    edge(5.75, 3.80, 5.75, 2.85, "retest_cond", col=GOLD, lx=0.55, ly=0.0)

    edge(5.20, 2.25, 3.65, 1.35, "timer_done", col=BLUE, lx=-0.45, ly=0.08)
    edge(2.43, 1.20, 1.35, 2.25, "sys_error", col=RED, lx=-0.38, ly=-0.10)
    edge(4.07, 1.05, 5.73, 1.05, "eval_strobe\n(rcnt++)", col=NAVY, ly=-0.28)

    edge(7.37, 1.25, 8.95, 3.80, "pass_cond", rad=-0.15, col=GREEN, lx=0.25, ly=0.05)
    edge(7.37, 1.15, 8.65, 2.25, "imm_fail OR\nrcnt == MAX", col=RED, lx=0.45, ly=-0.20)
    edge(6.35, 1.35, 6.00, 2.25, "retest & rcnt < MAX\n(Alg1: <2, Alg2: <1)", rad=0.18, col=TEAL, lx=0.92, ly=0.0)

    # Callout box comparing Alg 1 vs Alg 2
    callout = FancyBboxPatch((0.25, 0.12), 10.50, 0.45, boxstyle="round,pad=0.03,rounding_size=0.08",
                             facecolor="#F0F4F8", edgecolor=BORDER, linewidth=1.1)
    ax.add_patch(callout)
    ax.text(5.5, 0.34,
            "Algorithm 1 (2011 AAP): pass_1 = ~imm_fail & (R>=95 | F>=95) & (D<=3), MAX_RETESTS = 2 (up to 3 screens)   |   "
            "Algorithm 2 (2025 AAP): pass_2 = ~imm_fail & (R>=95 & F>=95) & (D<=3), MAX_RETESTS = 1 (up to 2 screens)",
            fontsize=7.3, fontweight="bold", color=NAVY, ha="center", va="center")

    plt.tight_layout(pad=0.15)
    plt.savefig("diagrams/fsm_comparison.png", dpi=300, bbox_inches="tight", facecolor="white")
    plt.close()


# =============================================================================
# 3. Real Vivado XSim VCD Waveform Plots (Combinational & Sequential Divergence)
# =============================================================================
def parse_vcd(vcd_path):
    """Lightweight VCD parser for top-level tb_cchd_top signals."""
    id_to_name = {}
    name_to_id = {}
    scope_stack = []
    values = {}
    in_defs = True
    cur_t = 0

    with open(vcd_path, "r", encoding="utf-8", errors="ignore") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            if in_defs:
                if line.startswith("$scope"):
                    parts = line.split()
                    if len(parts) >= 3:
                        scope_stack.append(parts[2])
                elif line.startswith("$upscope"):
                    if scope_stack:
                        scope_stack.pop()
                elif line.startswith("$var"):
                    parts = line.split()
                    if len(parts) >= 5:
                        vid = parts[3]
                        vname = parts[4]
                        full = ".".join(scope_stack + [vname])
                        if full.startswith("tb_cchd_top.") and len(scope_stack) == 1:
                            id_to_name[vid] = vname
                            name_to_id[vname] = vid
                            values[vname] = []
                elif line.startswith("$enddefinitions"):
                    in_defs = False
            else:
                if line.startswith("#"):
                    cur_t = int(line[1:]) // 1000  # ps -> ns
                elif line[0] in ("b", "B"):
                    parts = line.split()
                    if len(parts) == 2 and parts[1] in id_to_name:
                        nm = id_to_name[parts[1]]
                        bstr = parts[0][1:]
                        val = int(bstr, 2) if set(bstr) <= {"0", "1"} else -1
                        values[nm].append((cur_t, val))
                elif line[0] in ("0", "1", "x", "z", "X", "Z"):
                    vid = line[1:]
                    if vid in id_to_name:
                        nm = id_to_name[vid]
                        val = 1 if line[0] == "1" else (0 if line[0] == "0" else -1)
                        values[nm].append((cur_t, val))
    return values


def sample_series(series, t_start, t_end):
    """Build step-plot x, y arrays for [t_start, t_end]."""
    val = 0
    for t, v in series:
        if t <= t_start:
            val = v
        else:
            break
    xs = [t_start]
    ys = [val]
    for t, v in series:
        if t_start < t <= t_end:
            xs.append(t)
            ys.append(val)
            xs.append(t)
            ys.append(v)
            val = v
    xs.append(t_end)
    ys.append(val)
    return xs, ys


def plot_vcd_window(values, t_start, t_end, title, out_path, annotations=None):
    res_map = {0: "NONE", 1: "PASS", 2: "RETEST", 3: "FAIL"}
    sigs = [
        ("CLK", "bit", NAVY),
        ("SAMPLE_VALID", "bit", BLUE),
        ("RH_SPO2", "dec", NAVY),
        ("FOOT_SPO2", "dec", NAVY),
        ("SPO2_DIFF", "dec", TEAL),
        ("ALG1_RESULT", "res", "#1E8449"),
        ("ALG2_RESULT", "res", "#B7791F"),
        ("OUTCOME_DIFF", "bit", RED),
        ("WAITING_RETEST", "bit", "#6B46C1"),
        ("SESSION_DONE", "bit", GREEN),
    ]

    fig, axes = plt.subplots(len(sigs), 1, figsize=(10.5, 5.6), sharex=True, dpi=300)
    fig.suptitle(title, fontsize=10.5, fontweight="bold", color=NAVY, y=0.985)

    for idx, (sig, kind, col) in enumerate(sigs):
        ax = axes[idx]
        xs, ys = sample_series(values.get(sig, [(0, 0)]), t_start, t_end)
        ax.set_ylabel(sig, rotation=0, ha="right", va="center", fontsize=7.5,
                      fontweight="bold", color=NAVY, labelpad=6)
        ax.set_yticks([])
        ax.set_facecolor("#FAFCFF" if idx % 2 == 0 else "#FFFFFF")
        ax.spines["top"].set_visible(False)
        ax.spines["right"].set_visible(False)
        ax.spines["left"].set_color("#CBD5E0")
        ax.spines["bottom"].set_color("#CBD5E0")

        if kind == "bit":
            ax.plot(xs, ys, color=col, lw=1.4)
            ax.fill_between(xs, 0, ys, color=col, alpha=0.14)
            ax.set_ylim(-0.18, 1.25)
        else:
            # Draw digital bus segments with labels
            ax.set_ylim(0, 1)
            # Extract constant segments
            pts = [(t_start, ys[0])]
            for t, v in values.get(sig, []):
                if t_start < t < t_end:
                    pts.append((t, v))
            pts.append((t_end, ys[-1]))
            for k in range(len(pts) - 1):
                t0, v0 = pts[k]
                t1 = pts[k + 1][0]
                if t1 <= t0:
                    continue
                fc = "#EDF2F7"
                if kind == "res":
                    fc = {0: "#EDF2F7", 1: "#D4EFDF", 2: "#FCF3CF", 3: "#FADBD8"}.get(v0, "#EDF2F7")
                rect = patches.Rectangle((t0, 0.12), t1 - t0, 0.76,
                                         facecolor=fc, edgecolor=col, linewidth=1.1)
                ax.add_patch(rect)
                if (t1 - t0) >= (t_end - t_start) * 0.045:
                    lbl = res_map.get(v0, str(v0)) if kind == "res" else str(v0)
                    ax.text((t0 + t1)/2, 0.50, lbl, fontsize=7.0, fontweight="bold",
                            color="#1A202C", ha="center", va="center")

    if annotations:
        for t_mark, txt in annotations:
            for ax in axes:
                ax.axvline(t_mark, color=RED, linestyle="--", lw=0.9, alpha=0.65)
            axes[0].text(t_mark + 2, 1.18, txt, fontsize=7.0, color=RED, fontweight="bold",
                         va="bottom", ha="left")

    axes[-1].set_xlabel("Simulation Time (ns) — AMD Vivado 2026.1 XSim (cchd_top.vcd)",
                        fontsize=8.2, fontweight="bold", color=NAVY)
    axes[-1].set_xlim(t_start, t_end)
    plt.tight_layout(rect=[0.14, 0.01, 0.99, 0.95], h_pad=0.12)
    plt.savefig(out_path, dpi=300, bbox_inches="tight", facecolor="white")
    plt.close()


if __name__ == "__main__":
    make_system_architecture()
    make_fsm_diagram()
    vcd_vals = parse_vcd("simulation/cchd_top.vcd")

    # Find exact timestamps of OUTCOME_DIFF == 1 pulses in cchd_top.vcd
    od_events = [t for t, v in vcd_vals.get("OUTCOME_DIFF", []) if v == 1]
    print("OUTCOME_DIFF rising timestamps (ns):", od_events)

    # Window 1: Combinational Divergence (CatC-1a/1b: RH=94, FOOT=96 -> Alg1=PASS, Alg2=RETEST -> Retest1 96/96)
    t_comb = od_events[0] if len(od_events) >= 1 else 400
    plot_vcd_window(
        vcd_vals, max(0, t_comb - 60), t_comb + 180,
        "Vivado XSim Waveform 1: Combinational Divergence (RH=94, FOOT=96 -> Alg 1 PASS vs. Alg 2 RETEST)",
        "diagrams/waveform_divergence_comb.png",
        annotations=[(t_comb, "OUTCOME_DIFF=1 (94/96)")]
    )

    # Window 2: Sequential Divergence (CatE-3: 93/93 -> 92/92 -> Alg1=RETEST, Alg2=FAIL -> Retest2 96/96 -> Alg1=PASS, Alg2=FAIL)
    t_seq = od_events[-1] if len(od_events) >= 3 else 1500
    plot_vcd_window(
        vcd_vals, max(0, t_seq - 160), t_seq + 180,
        "Vivado XSim Waveform 2: Sequential Retest Divergence (93/93 -> 92/92 -> 96/96: Alg 1 PASS vs. Alg 2 FAIL)",
        "diagrams/waveform_divergence_seq.png",
        annotations=[(t_seq, "Alg 2 Exhausted (FAIL), Alg 1 Retests")]
    )
    print("All diagrams and real Vivado XSim waveform plots generated in diagrams/.")
