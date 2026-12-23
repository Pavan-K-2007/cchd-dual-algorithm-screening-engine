"""
Generate all three Phase 7 RVCE III Semester Main EL Deliverables:
  1. documentation/CCHD_Screening_Engine_EL_Report.pdf        (RVCE Main EL Report Format)
  2. documentation/CCHD_Screening_Engine_EL_Presentation.pptx (RVCE Main EL 16-Slide Deck)
  3. documentation/CCHD_Screening_Engine_EL_Poster_A2.pdf     (RVCE Main EL A2 Portrait Poster)
"""
import os
from PIL import Image as PILImage

# ReportLab imports
from reportlab.lib.pagesizes import A4, A2
from reportlab.lib.units import mm, inch
from reportlab.lib import colors
from reportlab.platypus import (
    SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle,
    Image, PageBreak, KeepTogether
)
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.enums import TA_CENTER, TA_LEFT, TA_JUSTIFY, TA_RIGHT
from reportlab.pdfgen import canvas as rl_canvas

# python-pptx imports
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE

os.makedirs("documentation", exist_ok=True)

LOGO_PATH = "diagrams/rvce_logo_image1.png"
ARCH_IMG = "diagrams/system_architecture.png"
FSM_IMG = "diagrams/fsm_comparison.png"
WF1_IMG = "diagrams/waveform_divergence_comb.png"
WF2_IMG = "diagrams/waveform_divergence_seq.png"

# Create a faint watermark version of the RVCE logo for report pages
WATERMARK_PATH = "diagrams/rvce_logo_watermark.png"
if os.path.exists(LOGO_PATH):
    im = PILImage.open(LOGO_PATH).convert("RGBA")
    r, g, b, a = im.split()
    a = a.point(lambda p: int(p * 0.10))
    wm = PILImage.merge("RGBA", (r, g, b, a))
    wm.save(WATERMARK_PATH)


# =============================================================================
# 1. RVCE MAIN EL REPORT (PDF)
# =============================================================================
def build_report():
    pdf_path = "documentation/CCHD_Screening_Engine_EL_Report.pdf"
    doc = SimpleDocTemplate(
        pdf_path,
        pagesize=A4,
        leftMargin=22 * mm,
        rightMargin=22 * mm,
        topMargin=20 * mm,
        bottomMargin=22 * mm,
        title="Dual-Algorithm CCHD Pulse-Oximetry Screening Engine - RVCE EL Report",
        author="P Sujith Kumar (1RV25EC126), Pallavi M C (1RV25EC127), Pavan K (1RV25EC128)"
    )

    styles = getSampleStyleSheet()
    NAVY_C = colors.HexColor("#1F3864")
    BORDER_C = colors.HexColor("#1F4E79")
    LIGHT_HDR = colors.HexColor("#D9E1F2")

    s_title = ParagraphStyle("RTitle", parent=styles["Normal"], fontName="Times-Bold",
                             fontSize=15, leading=20, alignment=TA_CENTER, textColor=colors.black)
    s_sub = ParagraphStyle("RSub", parent=styles["Normal"], fontName="Times-Bold",
                           fontSize=12, leading=16, alignment=TA_CENTER)
    s_chap = ParagraphStyle("RChap", parent=styles["Normal"], fontName="Times-Bold",
                            fontSize=14, leading=18, alignment=TA_CENTER, spaceBefore=6, spaceAfter=10,
                            textColor=NAVY_C)
    s_h2 = ParagraphStyle("RH2", parent=styles["Normal"], fontName="Times-Bold",
                          fontSize=11.5, leading=15, spaceBefore=10, spaceAfter=4, textColor=NAVY_C)
    s_h3 = ParagraphStyle("RH3", parent=styles["Normal"], fontName="Times-Bold",
                          fontSize=10.5, leading=14, spaceBefore=7, spaceAfter=3)
    s_body = ParagraphStyle("RBody", parent=styles["Normal"], fontName="Times-Roman",
                            fontSize=10.5, leading=14.5, alignment=TA_JUSTIFY, spaceAfter=6)
    s_bul = ParagraphStyle("RBul", parent=s_body, leftIndent=14, bulletIndent=6, spaceAfter=3)
    s_eq = ParagraphStyle("REq", parent=styles["Normal"], fontName="Courier-Bold",
                          fontSize=9.2, leading=13, alignment=TA_CENTER, spaceBefore=4, spaceAfter=6,
                          backColor=colors.HexColor("#F4F7FB"), borderPadding=5)
    s_cap = ParagraphStyle("RCap", parent=styles["Normal"], fontName="Times-Italic",
                           fontSize=9.2, leading=12, alignment=TA_CENTER, spaceBefore=3, spaceAfter=8)
    s_cell = ParagraphStyle("RCell", parent=styles["Normal"], fontName="Times-Roman",
                            fontSize=8.8, leading=11)
    s_cellb = ParagraphStyle("RCellB", parent=styles["Normal"], fontName="Times-Bold",
                             fontSize=8.8, leading=11)

    def make_table(data, col_widths, header=True):
        tbl_data = []
        for i, row in enumerate(data):
            st = s_cellb if (header and i == 0) else s_cell
            tbl_data.append([Paragraph(str(c), st) for c in row])
        t = Table(tbl_data, colWidths=col_widths, repeatRows=1 if header else 0)
        ts = [
            ("GRID", (0, 0), (-1, -1), 0.5, colors.HexColor("#555555")),
            ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
            ("LEFTPADDING", (0, 0), (-1, -1), 5),
            ("RIGHTPADDING", (0, 0), (-1, -1), 5),
            ("TOPPADDING", (0, 0), (-1, -1), 4),
            ("BOTTOMPADDING", (0, 0), (-1, -1), 4),
        ]
        if header:
            ts.append(("BACKGROUND", (0, 0), (-1, 0), LIGHT_HDR))
        t.setStyle(TableStyle(ts))
        return t

    def draw_page_chrome(c, doc_obj):
        page_num = doc_obj.page
        w, h = A4
        c.saveState()
        # Faint watermark on pages >= 2
        if page_num >= 2 and os.path.exists(WATERMARK_PATH):
            wm_sz = 92 * mm
            c.drawImage(WATERMARK_PATH, (w - wm_sz) / 2, (h - wm_sz) / 2,
                        width=wm_sz, height=wm_sz, mask="auto")
        # Footer on pages >= 2
        if page_num >= 2:
            c.setStrokeColor(BORDER_C)
            c.setLineWidth(0.7)
            c.line(22 * mm, 16 * mm, w - 22 * mm, 16 * mm)
            c.setFont("Times-Roman", 8.5)
            c.setFillColor(NAVY_C)
            c.drawString(22 * mm, 11.5 * mm, "Rashtreeya Sikshana Samithi Trust®")
            c.setFont("Times-Italic", 8.5)
            c.drawRightString(w - 22 * mm, 11.5 * mm, "Go, change the world®")
            if page_num == 4:
                c.setFont("Times-Roman", 9)
                c.setFillColor(colors.black)
                c.drawCentredString(w / 2, 11.5 * mm, "i")
            elif page_num == 5:
                c.setFont("Times-Roman", 9)
                c.setFillColor(colors.black)
                c.drawCentredString(w / 2, 11.5 * mm, "ii")
            elif page_num >= 6:
                c.setFont("Times-Roman", 9)
                c.setFillColor(colors.black)
                c.drawCentredString(w / 2, 11.5 * mm, str(page_num - 5))
        c.restoreState()

    story = []

    # --- PAGE 1: RVCE COVER PAGE ---
    hdr_tbl = Table(
        [[
            Image(LOGO_PATH, width=28 * mm, height=28 * mm) if os.path.exists(LOGO_PATH) else "",
            Paragraph("<b>RV COLLEGE OF ENGINEERING<br/>Bengaluru – 560 059</b>",
                      ParagraphStyle("CHdr", fontName="Times-Bold", fontSize=16, leading=21, alignment=TA_LEFT))
        ]],
        colWidths=[34 * mm, 130 * mm]
    )
    hdr_tbl.setStyle(TableStyle([("VALIGN", (0, 0), (-1, -1), "MIDDLE")]))
    story.append(hdr_tbl)
    story.append(Spacer(1, 14 * mm))
    story.append(Paragraph("REPORT ON ANALYSIS AND DESIGN OF DIGITAL CIRCUITS (ADDC)", s_sub))
    story.append(Spacer(1, 2 * mm))
    story.append(Paragraph("EXPERIENTIAL LEARNING — III SEMESTER", s_sub))
    story.append(Spacer(1, 2 * mm))
    story.append(Paragraph("ACY 2026-27", s_sub))
    story.append(Spacer(1, 12 * mm))
    story.append(Paragraph("<b>Theme :</b> Digital Systems &amp; Hardware Logic Design",
                           ParagraphStyle("Th", fontName="Times-Bold", fontSize=12, leading=16)))
    story.append(Spacer(1, 3 * mm))
    story.append(Paragraph(
        "<b>Title :</b> <i>Dual-Algorithm Critical Congenital Heart Disease (CCHD) Pulse-Oximetry Screening Engine</i>",
        ParagraphStyle("Ti", fontName="Times-Bold", fontSize=13, leading=18)))
    story.append(Spacer(1, 10 * mm))

    story.append(make_table([
        ["SL. No.", "USN", "Name", "Prog."],
        ["1", "1RV25EC126", "P SUJITH KUMAR", "ECE"],
        ["2", "1RV25EC127", "PALLAVI M C", "ECE"],
        ["3", "1RV25EC128", "PAVAN K", "ECE"],
    ], [18 * mm, 42 * mm, 76 * mm, 28 * mm]))
    story.append(Spacer(1, 14 * mm))
    story.append(Paragraph("<b>Project Evaluators</b>",
                           ParagraphStyle("Ev", fontName="Times-Bold", fontSize=11, alignment=TA_CENTER, spaceAfter=4)))
    eval_tbl = make_table([
        ["SL. No.", "Name of the Evaluators (Enter the Names in Capitals)"],
        ["1.", ""], ["2.", ""], ["3.", ""], ["4.", ""], ["5.", ""],
    ], [20 * mm, 144 * mm])
    story.append(eval_tbl)
    story.append(Spacer(1, 8 * mm))
    mentor_tbl = Table([
        ["", ""],
        [Paragraph("<b>Name of the Faculty Mentor</b>", s_cellb),
         Paragraph("<b>Name of the Chief Faculty Mentor</b>", s_cellb)]
    ], colWidths=[82 * mm, 82 * mm], rowHeights=[16 * mm, 8 * mm])
    mentor_tbl.setStyle(TableStyle([("GRID", (0, 0), (-1, -1), 0.5, colors.black),
                                    ("VALIGN", (0, 0), (-1, -1), "MIDDLE")]))
    story.append(mentor_tbl)
    story.append(PageBreak())

    # --- PAGE 2: CERTIFICATE ---
    if os.path.exists(LOGO_PATH):
        story.append(Image(LOGO_PATH, width=28 * mm, height=28 * mm))
    story.append(Spacer(1, 4 * mm))
    story.append(Paragraph("<b>RV College of Engineering®</b>", s_title))
    story.append(Paragraph("Mysore Road, RV Vidyaniketan Post, Bengaluru – 560059, Karnataka, India",
                           ParagraphStyle("Addr", fontName="Times-Roman", fontSize=10, alignment=TA_CENTER, spaceAfter=10)))
    story.append(Paragraph("CERTIFICATE", s_chap))
    story.append(Paragraph(
        "Certified that the project work titled <b><i>Dual-Algorithm Critical Congenital Heart Disease (CCHD) "
        "Pulse-Oximetry Screening Engine</i></b> is carried out by <b>P Sujith Kumar (1RV25EC126)</b>, "
        "<b>Pallavi M C (1RV25EC127)</b>, and <b>Pavan K (1RV25EC128)</b>, who are bonafide students "
        "of RV College of Engineering, Bengaluru, in partial fulfilment of the <b>Analysis and Design of Digital "
        "Circuits (ADDC) Experiential Learning</b> during the academic year 2026-27. It is certified that all "
        "corrections/suggestions indicated for the Internal Assessment have been incorporated in the report. "
        "The report has been approved as it satisfies the academic requirements in respect of experiential "
        "learning work prescribed by the institution.", s_body))
    story.append(Spacer(1, 22 * mm))
    sig_tbl = Table([
        [Paragraph("<b>Signature of Faculty Mentor</b><br/>Name:", s_cellb),
         Paragraph("<b>Signature of Chief Faculty Mentor</b><br/>Name:", s_cellb)]
    ], colWidths=[84 * mm, 82 * mm])
    story.append(sig_tbl)
    story.append(Spacer(1, 14 * mm))
    story.append(Paragraph("<b>External Viva</b>", ParagraphStyle("EV", fontName="Times-Bold", fontSize=11, alignment=TA_CENTER, spaceAfter=8)))
    viva_tbl = Table([
        [Paragraph("<b>Name of Examiners</b>", s_cellb), Paragraph("<b>Signature with Date</b>", s_cellb)],
        ["1.", ""], ["2.", ""]
    ], colWidths=[90 * mm, 76 * mm], rowHeights=[8 * mm, 12 * mm, 12 * mm])
    story.append(viva_tbl)
    story.append(PageBreak())

    # --- PAGE 3: DECLARATION ---
    if os.path.exists(LOGO_PATH):
        story.append(Image(LOGO_PATH, width=28 * mm, height=28 * mm))
    story.append(Spacer(1, 4 * mm))
    story.append(Paragraph("<b>RV College of Engineering®</b>", s_title))
    story.append(Paragraph("Mysore Road, RV Vidyaniketan Post, Bengaluru – 560059, Karnataka, India",
                           ParagraphStyle("Addr2", fontName="Times-Roman", fontSize=10, alignment=TA_CENTER, spaceAfter=10)))
    story.append(Paragraph("DECLARATION", s_chap))
    story.append(Paragraph(
        "We, <b>P Sujith Kumar (1RV25EC126)</b>, <b>Pallavi M C (1RV25EC127)</b>, and <b>Pavan K (1RV25EC128)</b>, "
        "students of RV College of Engineering, Bengaluru, hereby declare that "
        "the Analysis and Design of Digital Circuits (ADDC) Experiential Learning project titled "
        "<b><i>‘Dual-Algorithm Critical Congenital Heart Disease (CCHD) Pulse-Oximetry Screening Engine’</i></b> "
        "has been carried out by us and submitted in partial fulfilment of the requirements of the course during "
        "the academic year 2026-27.", s_body))
    story.append(Paragraph(
        "We also declare that any Intellectual Property Rights generated out of this project carried out at RVCE "
        "will be the property of RV College of Engineering, Bengaluru, and we will be one of the authors of the same.", s_body))
    story.append(Paragraph(
        "<b>Academic Non-Clinical Disclaimer:</b> This project is strictly an academic digital circuit design and "
        "Verilog HDL simulation demonstration. It is not a clinically validated medical device and must never be "
        "used to diagnose CCHD or make patient-care decisions.", s_body))
    story.append(Spacer(1, 14 * mm))
    story.append(Paragraph("Place: Bengaluru<br/>Date:", s_body))
    story.append(Spacer(1, 10 * mm))
    story.append(Table([
        [Paragraph("<b>Name</b>", s_cellb), Paragraph("<b>Signature</b>", s_cellb)],
        ["P Sujith Kumar (1RV25EC126)", ""],
        ["Pallavi M C (1RV25EC127)", ""],
        ["Pavan K (1RV25EC128)", ""]
    ], colWidths=[90 * mm, 76 * mm], rowHeights=[8 * mm, 12 * mm, 12 * mm, 12 * mm]))
    story.append(PageBreak())

    # --- PAGE 4: ABSTRACT ---
    story.append(Paragraph("ABSTRACT", s_chap))
    story.append(Paragraph(
        "Critical Congenital Heart Disease (CCHD) accounts for a substantial share of neonatal mortality when "
        "undetected before nursery discharge. Universal newborn pulse-oximetry screening evaluates preductal "
        "(right hand) and postductal (foot) oxygen saturation (SpO2) readings using structured clinical decision "
        "rules. In January 2025, the American Academy of Pediatrics (AAP) endorsed an updated screening algorithm "
        "that tightened the passing criterion from >=95% in either measurement site (2011 AAP standard) to >=95% "
        "in both sites simultaneously, while reducing permitted retests from two to one.", s_body))
    story.append(Paragraph(
        "This project translates both clinical protocols into a modular, synthesizable Verilog-2001 digital "
        "hardware screening engine. The architecture comprises a 7-bit unsigned input capture and range-validation "
        "interface (>100 fault detection), a dual-subtractor absolute difference calculator (|RH - FOOT|), a "
        "minimized gate-level threshold comparator bank (<90%, <95%, >=95%, >3%, <=3%), two completely independent "
        "9-state Moore Finite State Machine (FSM) screening engines with separate retest and measurement counters, "
        "a divergence-safe session coordinator with a parameterized retest-interval timer, a dual-mode outcome "
        "comparator, and an LED/7-segment display decoder.", s_body))
    story.append(Paragraph(
        "All 10 RTL modules and 3 Verilog-2001 testbenches were verified using AMD Vivado 2026.1 XSim with zero "
        "RTL compiler warnings and 46/46 passing checks across clear pass, immediate fail, boundary (90%, 94%, "
        "95%, diff=3%, diff=4%), repeated-measurement, invalid-input, reset, and mode-isolation categories. "
        "Waveforms confirm both combinational divergence (e.g., RH=94%, FOOT=96% -> 2011 PASS vs. 2025 RETEST) "
        "and sequential retest-counter divergence. The system is an academic digital circuit demonstration and "
        "does not constitute a clinically validated medical device.", s_body))
    story.append(PageBreak())

    # --- PAGE 5: TABLE OF CONTENTS ---
    story.append(Paragraph("TABLE OF CONTENTS", s_chap))
    toc_rows = [
        ["Section", "Description"],
        ["Abstract", "Executive summary of hardware design and verification (Page i)"],
        ["Chapter 1: Introduction", "Background, Problem Statement, Literature Review, 2011 vs. 2025 Comparison, Objectives"],
        ["Chapter 2: Solution Design", "System Architecture, Block Diagram, Combinational Logic, Boolean Equations, Truth Tables, Sequential Circuits, Independent Moore FSMs"],
        ["Chapter 3: Implementation Details", "Verilog-2001 Module Hierarchy (10 Modules), Vivado 2026.1 Simulation Methodology, FPGA Readiness (Basys 3 / Nexys A7)"],
        ["Chapter 4: Results & Discussion", "46/46 Verification Matrix (Categories A–F), Real Vivado XSim Waveforms, Divergence Analysis, Advantages & Limitations"],
        ["Chapter 5: Conclusion & Future Scope", "Key Findings, Outcome of Work, Future Scope, Personal Reflection"],
        ["References", "Authoritative Clinical (AAP 2011, AAP 2025, CDC) & Digital Design Citations"],
    ]
    story.append(make_table(toc_rows, [56 * mm, 110 * mm]))
    story.append(PageBreak())

    # --- CHAPTER 1: INTRODUCTION ---
    story.append(Paragraph("CHAPTER 1: INTRODUCTION", s_chap))
    story.append(Paragraph("1.1 Background & Existing Screening Methods", s_h2))
    story.append(Paragraph(
        "Pulse oximetry provides a non-invasive method to screen newborns >=24 hours of age for Critical "
        "Congenital Heart Disease (CCHD) by measuring preductal oxygen saturation in the right hand (R) and "
        "postductal saturation in either foot (F). Because ductal-dependent cardiac lesions cause right-to-left "
        "shunting of deoxygenated blood across the ductus arteriosus, affected newborns exhibit either low "
        "absolute saturation (<90% or 90–94%) or a preductal–postductal differential exceeding 3%.", s_body))
    story.append(Paragraph(
        "Historically, clinical nurseries relied on manual look-up flowcharts or software calculators. From an "
        "Analysis and Design of Digital Circuits (ADDC) standpoint, these deterministic multi-step decision rules "
        "are ideal candidates for dedicated combinational and sequential digital hardware using magnitude "
        "comparators, unsigned subtractors, counters, and Moore Finite State Machines (FSMs).", s_body))

    story.append(Paragraph("1.2 Problem Statement", s_h2))
    story.append(Paragraph(
        "To design, implement in synthesizable Verilog-2001, and rigorously verify a hardware-oriented "
        "Dual-Algorithm CCHD Pulse-Oximetry Screening Engine that independently executes both the original 2011 "
        "AAP algorithm and the updated 2025 AAP algorithm on 7-bit unsigned SpO2 inputs, detects invalid readings "
        "(>100%), manages multi-measurement retests via a parameterized hardware timer, and explicitly compares "
        "both engines’ decisions to highlight inter-algorithm agreement and divergence.", s_body))

    story.append(Paragraph("1.3 Literature Review & Verified Algorithm Comparison", s_h2))
    story.append(Paragraph(
        "1. <b>Kemper et al. (2011) [1]:</b> Established the original AAP/AHA/ACCF universal CCHD screening "
        "algorithm. Passing required >=95% in <i>either</i> the right hand or foot with an absolute difference "
        "<=3%, immediate failure occurred at <90% in either site, and up to two 1-hour retests (3 total screens) "
        "were permitted for indeterminate readings.", s_bul))
    story.append(Paragraph(
        "2. <b>Oster et al. / AAP Clinical Report (Jan 2025) [2] &amp; CDC Guidance [3]:</b> Endorsed a simplified "
        "algorithm requiring >=95% in <i>both</i> the right hand and foot (and <=3% difference) to pass, while "
        "reducing permitted retests to <i>one</i> (2 total screens) to improve sensitivity and shorten time to "
        "diagnostic evaluation.", s_bul))
    story.append(Spacer(1, 3 * mm))

    story.append(make_table([
        ["Parameter", "Algorithm 1 (2011 AAP) [1]", "Algorithm 2 (2025 AAP) [2,3]", "Digital Hardware Impact"],
        ["Immediate FAIL", "R < 90% OR F < 90%", "R < 90% OR F < 90%", "Identical <90 comparator flag"],
        ["PASS Site Rule", "EITHER site >= 95%", "BOTH sites >= 95%", "OR gate vs. AND gate"],
        ["PASS Diff Rule", "|R - F| <= 3%", "|R - F| <= 3%", "Identical <=3 comparator flag"],
        ["Max Retests", "2 retests (3 total screens)", "1 retest (2 total screens)", "Separate counters (MAX=2 vs 1)"],
        ["Retest Interval", "1 hour", "1 hour", "Parameterized timer_counter"],
    ], [30 * mm, 42 * mm, 44 * mm, 50 * mm]))
    story.append(Paragraph("Table 1: Verified specification comparison of 2011 vs. 2025 AAP CCHD screening algorithms.", s_cap))

    story.append(Paragraph("1.4 Objectives", s_h2))
    for obj in [
        "Validate exact clinical decision thresholds and boundary rules from authoritative AAP (2011, 2025) and CDC sources.",
        "Design a modular datapath + control digital architecture using ADDC building blocks (comparators, subtractors, MUXes, counters, Moore FSMs).",
        "Derive minimized gate-level Boolean equations and truth tables for all combinational circuits.",
        "Implement 10 synthesizable Verilog-2001 modules maintaining strict independence between Algorithm 1 and Algorithm 2.",
        "Verify all 6 test categories (A–F) in AMD Vivado 2026.1 XSim and confirm both combinational and sequential divergence."
    ]:
        story.append(Paragraph(f"• {obj}", s_bul))

    story.append(PageBreak())

    # --- CHAPTER 2: SOLUTION DESIGN & DIGITAL ARCHITECTURE ---
    story.append(Paragraph("CHAPTER 2: SOLUTION DESIGN & DIGITAL CIRCUIT ARCHITECTURE", s_chap))
    story.append(Paragraph("2.1 Proposed System Architecture & Block Diagram", s_h2))
    story.append(Paragraph(
        "The system uses a four-stage Datapath + Control Path hardware architecture (Figure 1). A shared front-end "
        "(Modules A, B, C) captures and range-checks the 7-bit SpO2 inputs, computes DIFF = |R - F|, and generates "
        "parallel threshold flags. Two completely independent screening engines (Modules D and E) evaluate the 2011 "
        "and 2025 rules using separate decision gates, Moore FSMs, retest counters, and measurement counters. Module F "
        "(control_unit + timer_counter) coordinates capture strobes, MODE latching, and divergence-safe retest "
        "servicing, while Modules G and H perform dual-mode outcome comparison and LED/7-segment decoding.", s_body))
    if os.path.exists(ARCH_IMG):
        story.append(Image(ARCH_IMG, width=164 * mm, height=92 * mm))
        story.append(Paragraph("Figure 1: Complete modular digital architecture and signal flow of cchd_top.", s_cap))

    story.append(Paragraph("2.2 Combinational Logic Design, Boolean Expressions & Truth Tables", s_h2))
    story.append(Paragraph("<b>1. Input Range Validator (Module A — X &gt; 100):</b> Since 100 = 7'b110_0100, "
                           "an unsigned 7-bit input X = b6..b0 exceeds 100 iff:", s_body))
    story.append(Paragraph("X_gt_100 = b6 &amp; b5 &amp; (b4 | b3 | (b2 &amp; (b1 | b0)))   ;   INVALID = RH_gt_100 | FOOT_gt_100", s_eq))

    story.append(Paragraph("<b>2. Absolute Difference Calculator (Module B — DIFF = |R - F|):</b> "
                           "Two 7-bit unsigned two’s-complement subtractors compute {C7, S_RF} = R + ~F + 1 and "
                           "S_FR = F + ~R + 1. Carry-out C7 = 1 iff R >= F, driving a 7-bit 2:1 multiplexer:", s_body))
    story.append(Paragraph("DIFF[6:0] = C7 ? S_RF[6:0] : S_FR[6:0]   (Guaranteed 0 <= DIFF <= 100, zero overflow)", s_eq))

    story.append(Paragraph("<b>3. Minimized Threshold Comparators (Module C — 90=101_1010, 95=101_1111, 3=000_0011):</b>", s_body))
    story.append(Paragraph(
        "X_ge_95 = b6 &amp; (b5 | (b4 &amp; b3 &amp; b2 &amp; b1 &amp; b0))   |   X_lt_95 = ~X_ge_95<br/>"
        "X_ge_90 = b6 &amp; (b5 | (b4 &amp; b3 &amp; (b2 | b1)))              |   X_lt_90 = ~X_ge_90<br/>"
        "D_gt_3  = d6 | d5 | d4 | d3 | d2                                  |   D_le_3  = ~D_gt_3", s_eq))

    story.append(Paragraph("<b>4. Independent Decision Equations (Modules D &amp; E):</b> Let L_R=(R<90), L_F=(F<90), "
                           "H_R=(R>=95), H_F=(F>=95), E_D=(D<=3):", s_body))
    story.append(Paragraph(
        "Alg 1 (2011): F_imm1 = L_R | L_F ;  PASS_1 = ~F_imm1 &amp; (H_R | H_F) &amp; E_D ;  RETEST_1 = ~F_imm1 &amp; ~PASS_1<br/>"
        "Alg 2 (2025): F_imm2 = L_R | L_F ;  PASS_2 = ~F_imm2 &amp; (H_R &amp; H_F) &amp; E_D ;  RETEST_2 = ~F_imm2 &amp; ~PASS_2", s_eq))

    story.append(make_table([
        ["H_R (>=95)", "H_F (>=95)", "E_D (D<=3)", "Alg 1 (2011)", "Alg 2 (2025)", "Comparison"],
        ["0", "0", "0 / 1", "RETEST", "RETEST", "BOTH_RETEST"],
        ["0", "1", "1", "PASS (OR met)", "RETEST (R<95)", "OUTCOME_DIFF"],
        ["1", "0", "1", "PASS (OR met)", "RETEST (F<95)", "OUTCOME_DIFF"],
        ["1", "1", "0", "RETEST (D>=4)", "RETEST (D>=4)", "BOTH_RETEST"],
        ["1", "1", "1", "PASS", "PASS", "BOTH_PASS"],
    ], [24 * mm, 24 * mm, 24 * mm, 30 * mm, 32 * mm, 32 * mm]))
    story.append(Paragraph("Table 2: Decision truth table in the valid non-immediate-fail region (L_R = 0, L_F = 0).", s_cap))

    story.append(Paragraph("2.3 Sequential Logic & Independent Moore FSM Design", s_h2))
    story.append(Paragraph(
        "Sequential hardware includes 7-bit synchronous input registers, 4-bit FSM state registers (9 states: "
        "IDLE, INPUT_CAPTURE, INITIAL_EVALUATION, RETEST_REQUIRED, RETEST_CAPTURE, RETEST_EVALUATION, "
        "SCREEN_PASS, SCREEN_FAIL, ERROR), separate 2-bit retest counters (MAX_RETESTS = 2 for Alg 1; 1 for Alg 2), "
        "separate 2-bit measurement counters, a 2-bit MODE latch, and a parameterized retest interval timer "
        "(WAIT_CYCLES = 6 in simulation, abstracting the 1-hour clinical interval). Both engines are pure Moore FSMs "
        "so all outputs are glitch-free functions of the registered state (Figure 2).", s_body))
    if os.path.exists(FSM_IMG):
        story.append(Image(FSM_IMG, width=164 * mm, height=78 * mm))
        story.append(Paragraph("Figure 2: 9-state Moore FSM state-transition diagram for Algorithm 1 (MAX=2) and Algorithm 2 (MAX=1).", s_cap))

    story.append(PageBreak())

    # --- CHAPTER 3: IMPLEMENTATION DETAILS ---
    story.append(Paragraph("CHAPTER 3: VERILOG HDL IMPLEMENTATION & VERIFICATION", s_chap))
    story.append(Paragraph("3.1 Synthesizable Verilog-2001 Module Hierarchy", s_h2))
    story.append(Paragraph(
        "All hardware modules were written in strict synthesizable Verilog-2001 with separate combinational "
        "(always @(*)) and sequential (always @(posedge clk)) blocks, non-blocking sequential assignments (<=), "
        "synchronous active-high reset, and full default assignments to guarantee zero latch inference (Table 3).", s_body))
    story.append(make_table([
        ["Module", "RTL File", "Hardware Type", "Primary Function"],
        ["A", "rtl/input_interface.v", "Comb + Seq", "Gate-level >100 check + 7-bit D-FF input registers"],
        ["B", "rtl/spo2_difference.v", "Combinational", "Dual 7-bit two's-complement subtractors + 2:1 MUX"],
        ["C", "rtl/threshold_comparator.v", "Combinational", "Minimized <90, <95, >=95, >3, <=3 comparators"],
        ["D", "rtl/algorithm_2011.v", "Comb + Seq FSM", "Independent 2011 AAP engine (OR gate, MAX_RETESTS=2)"],
        ["E", "rtl/algorithm_updated.v", "Comb + Seq FSM", "Independent 2025 AAP engine (AND gate, MAX_RETESTS=1)"],
        ["F", "rtl/control_unit.v", "Seq FSM", "8-state session coordinator, MODE latch, capture gating"],
        ["Timer", "rtl/timer_counter.v", "Sequential", "Parameterized WAIT_CYCLES retest interval counter"],
        ["G", "rtl/comparison_unit.v", "Combinational", "BOTH_PASS, BOTH_FAIL, BOTH_RETEST, OUTCOME_DIFF"],
        ["H", "rtl/output_decoder.v", "Combinational", "Error-gated LED decoders + Binary-to-BCD + 7-seg"],
        ["Top", "rtl/cchd_top.v", "Structural", "Top-level integration of all 9 submodules"],
    ], [16 * mm, 44 * mm, 28 * mm, 78 * mm]))
    story.append(Paragraph("Table 3: Complete synthesizable Verilog-2001 module inventory.", s_cap))

    story.append(Paragraph("3.2 Simulation Methodology & FPGA Readiness", s_h2))
    story.append(Paragraph(
        "Verification was executed in <b>AMD Vivado 2026.1 XSim</b> (xvlog, xelab, xsim) using three self-checking "
        "testbenches: standalone unit testbenches for Algorithm 1 (tb_algorithm_2011.v) and Algorithm 2 "
        "(tb_algorithm_updated.v), followed by a comprehensive top-level testbench (tb_cchd_top.v) covering all "
        "six test categories (A–F). All 10 RTL modules compiled with zero warnings.", s_body))
    story.append(Paragraph(
        "<b>FPGA Readiness (Digilent Basys 3 / Nexys A7):</b> Although physical board deployment was deferred per "
        "course scope, the top-level interface is directly FPGA-ready: slide switches supply RH_SPO2 and FOOT_SPO2, "
        "push buttons drive START and RESET, discrete LEDs map to LED_ALG1[2:0] and LED_ALG2[2:0], and common-anode "
        "7-segment cathodes connect directly to DIFF_SEG_TENS[6:0] and DIFF_SEG_ONES[6:0].", s_body))

    story.append(PageBreak())

    # --- CHAPTER 4: RESULTS AND DISCUSSION ---
    story.append(Paragraph("CHAPTER 4: RESULTS AND DISCUSSION", s_chap))
    story.append(Paragraph("4.1 Complete Verification Results (46 / 46 Passed)", s_h2))
    story.append(make_table([
        ["Category / Case", "Inputs (RH, FOOT)", "Exp Alg 1 (2011)", "Exp Alg 2 (2025)", "Simulated Output", "Status"],
        ["Unit: Alg 1", "10 unit tests", "Per 2011 spec", "—", "10/10 PASS (0 FAIL)", "PASS"],
        ["Unit: Alg 2", "6 unit tests", "—", "Per 2025 spec", "6/6 PASS (0 FAIL)", "PASS"],
        ["Cat A: Clear PASS", "98/97, 96/96, 95/98", "PASS", "PASS", "BOTH_PASS=1 (3/3)", "PASS"],
        ["Cat B: Imm. FAIL", "89/98, 98/89, 85/86", "FAIL", "FAIL", "BOTH_FAIL=1 (3/3)", "PASS"],
        ["Cat C-1a: Diverge", "94, 96 (D=2)", "PASS", "RETEST", "A1=01, A2=10, DIFF=1", "PASS"],
        ["Cat C-1b: Retest 1", "96, 96 (D=0)", "PASS (locked)", "PASS (R2=1)", "BOTH_PASS=1, R1=0, R2=1", "PASS"],
        ["Cat C-2/3: D=4", "96/92, 95/91", "RETEST", "RETEST", "BOTH_RETEST=1 (2/2)", "PASS"],
        ["Cat D: Boundaries", "90/90, 94/94, 95/95, 98/95, 95/92, 99/95", "R, R, P, P, P, R", "R, R, P, P, R, R", "6/6 PASS (95/92 DIFF=1)", "PASS"],
        ["Cat E-3b: Seq Div", "93/93 -> 92/92", "RETEST (R1=1)", "FAIL (R2=1)", "A1=10, A2=11, DIFF=1", "PASS"],
        ["Cat E-3c: Final Div", "-> 96/96 (Retest 2)", "PASS (R1=2)", "FAIL (locked)", "A1=01, A2=11, DIFF=1", "PASS"],
        ["Cat E-4: Exhausted", "93/93 -> 92/92 -> 91/91", "FAIL (R1=2)", "FAIL (R2=1)", "BOTH_FAIL=1", "PASS"],
        ["Cat F: Faults/Mode", ">100, No Valid, Reset, Mode 01/10", "Error/Safe/Iso", "Error/Safe/Iso", "6/6 PASS (ERROR_FLAG=1)", "PASS"],
    ], [28 * mm, 32 * mm, 24 * mm, 24 * mm, 42 * mm, 16 * mm]))
    story.append(Paragraph("Table 4: Consolidated AMD Vivado 2026.1 XSim verification matrix (46/46 PASSED, 0 FAILED).", s_cap))

    story.append(Paragraph("4.2 Real Vivado XSim Waveforms — Inter-Algorithm Divergence", s_h2))
    if os.path.exists(WF1_IMG):
        story.append(Image(WF1_IMG, width=164 * mm, height=84 * mm))
        story.append(Paragraph("Figure 3: Real Vivado XSim waveform (cchd_top.vcd) showing Combinational Divergence at RH=94, FOOT=96.", s_cap))
    if os.path.exists(WF2_IMG):
        story.append(Image(WF2_IMG, width=164 * mm, height=84 * mm))
        story.append(Paragraph("Figure 4: Real Vivado XSim waveform (cchd_top.vcd) showing Sequential Retest-Counter Divergence (93/93 -> 92/92 -> 96/96).", s_cap))

    story.append(Paragraph("4.3 Advantages & Limitations", s_h2))
    story.append(Paragraph(
        "<b>Advantages:</b> Deterministic single-cycle combinational evaluation, glitch-free Moore FSM outputs, "
        "complete hardware isolation between the 2011 and 2025 engines, built-in invalid-input rejection (>100), "
        "and parameterized timing suitable for both fast simulation and real-time FPGA clocks.", s_body))
    story.append(Paragraph(
        "<b>Limitations:</b> Operates on simulated digital 7-bit inputs rather than physical optical pulse-oximetry "
        "sensors; abstracts the 1-hour wait to 6 clock cycles in simulation; and is strictly an academic digital "
        "circuit demonstration, not a clinically validated medical device.", s_body))

    story.append(PageBreak())

    # --- CHAPTER 5: CONCLUSION, FUTURE SCOPE & REFERENCES ---
    story.append(Paragraph("CHAPTER 5: CONCLUSION AND FUTURE SCOPE", s_chap))
    story.append(Paragraph("5.1 Summary of Key Findings", s_h2))
    story.append(Paragraph(
        "This project successfully demonstrated how two distinct clinical decision protocols—the original 2011 "
        "AAP CCHD screening algorithm and the updated 2025 AAP algorithm—translate cleanly into independent "
        "combinational and sequential digital circuits. Minimized gate-level comparators, dual-subtractor absolute "
        "difference hardware, and two independent 9-state Moore FSMs were implemented in synthesizable Verilog-2001 "
        "and verified to 100% pass rate (46/46 tests) in AMD Vivado 2026.1 XSim.", s_body))

    story.append(Paragraph("5.2 Outcome of the Work", s_h2))
    story.append(Paragraph(
        "Complete open-source hardware repository containing 10 synthesizable Verilog-2001 RTL modules, 3 self-checking "
        "testbenches, Vivado XSim automation scripts, VCD waveform captures, traceability matrix, and academic "
        "documentation hosted at: https://github.com/Pavan-K-2007/cchd-dual-algorithm-screening-engine.", s_body))

    story.append(Paragraph("5.3 Future Scope", s_h2))
    for fs in [
        "Synthesize and deploy cchd_top onto a Digilent Basys 3 or Nexys A7 Artix-7 FPGA board with live switch/7-segment I/O.",
        "Add UART telemetry output to stream hardware screening states to an external logging terminal.",
        "Extend the front-end with a digital moving-average filter for noisy ADC-digitized SpO2 streams in an academic testbed."
    ]:
        story.append(Paragraph(f"• {fs}", s_bul))

    story.append(Paragraph("5.4 Personal Reflection", s_h2))
    story.append(Paragraph(
        "<b>P Sujith Kumar (1RV25EC126):</b> Working on the combinational comparator derivations, absolute "
        "difference subtractor architecture, and boundary test vectors deepened my understanding of how "
        "Boolean minimization directly reduces hardware complexity while guaranteeing deterministic evaluation.", s_body))
    story.append(Paragraph(
        "<b>Pallavi M C (1RV25EC127):</b> Validating the 2011 and 2025 AAP screening protocols and verifying "
        "each edge case in Vivado XSim highlighted the importance of thorough requirements traceability, "
        "independent engine isolation, and clear technical documentation.", s_body))
    story.append(Paragraph(
        "<b>Pavan K (1RV25EC128):</b> Translating real-world clinical specifications into gate-level Boolean "
        "equations, independent Moore FSMs, and synthesizable Verilog-2001 reinforced the practical power of ADDC "
        "fundamentals. Designing divergence-safe coordination between two autonomous state machines and verifying "
        "every boundary condition in AMD Vivado XSim highlighted the rigor required in digital hardware engineering.", s_body))

    story.append(Spacer(1, 8 * mm))
    story.append(Paragraph("REFERENCES", s_chap))
    refs = [
        "[1] A. R. Kemper et al., \"Strategies for Implementing Screening for Critical Congenital Heart Disease,\" Pediatrics, vol. 128, no. 5, pp. e1259–e1267, Nov. 2011.",
        "[2] M. E. Oster, N. M. Pinto, A. K. Pramanik et al. (AAP), \"Newborn Screening for Critical Congenital Heart Disease: A New Algorithm and Other Updated Recommendations,\" Pediatrics, vol. 155, no. 1, art. e2024069667, Jan. 2025.",
        "[3] Centers for Disease Control and Prevention (CDC), \"Clinical Screening and Diagnosis for Critical Congenital Heart Defects (CCHDs),\" https://www.cdc.gov/heart-defects/hcp/screening/.",
        "[4] IEEE Standard Verilog Hardware Description Language, IEEE Std 1364-2001, 2001.",
        "[5] M. M. Mano and M. D. Ciletti, Digital Design: With an Introduction to the Verilog HDL, 6th ed., Pearson, 2018."
    ]
    for r in refs:
        story.append(Paragraph(r, s_bul))

    doc.build(story, onFirstPage=draw_page_chrome, onLaterPages=draw_page_chrome)
    print("Generated:", pdf_path)


# =============================================================================
# 2. RVCE MAIN EL PRESENTATION (PPTX — 16 SLIDES)
# =============================================================================
def build_presentation():
    pptx_path = "documentation/CCHD_Screening_Engine_EL_Presentation.pptx"
    prs = Presentation()
    prs.slide_width = Inches(13.333)
    prs.slide_height = Inches(7.5)
    blank = prs.slide_layouts[6]

    C_NAVY = RGBColor(0x1F, 0x38, 0x64)
    C_BLUE = RGBColor(0x2E, 0x5B, 0x9A)
    C_GOLD = RGBColor(0xD9, 0x9B, 0x00)
    C_AMBER = RGBColor(0xFF, 0xC0, 0x00)
    C_DARK = RGBColor(0x1A, 0x20, 0x2C)
    C_GRAY = RGBColor(0x4A, 0x55, 0x68)
    C_WHITE = RGBColor(0xFF, 0xFF, 0xFF)
    C_BG = RGBColor(0xF7, 0xFA, 0xFC)

    def add_header(slide, title, num):
        # Top navy bar
        bar = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0), Inches(0), Inches(13.333), Inches(0.95))
        bar.fill.solid(); bar.fill.fore_color.rgb = C_NAVY; bar.line.fill.background()
        # Gold accent line
        acc = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0), Inches(0.95), Inches(13.333), Inches(0.06))
        acc.fill.solid(); acc.fill.fore_color.rgb = C_AMBER; acc.line.fill.background()
        tb = slide.shapes.add_textbox(Inches(0.55), Inches(0.15), Inches(11.5), Inches(0.65))
        p = tb.text_frame.paragraphs[0]
        p.text = title; p.font.name = "Calibri"; p.font.size = Pt(28); p.font.bold = True; p.font.color.rgb = C_WHITE
        # Footer
        ft = slide.shapes.add_textbox(Inches(0.55), Inches(7.08), Inches(10.0), Inches(0.32))
        fp = ft.text_frame.paragraphs[0]
        fp.text = "RV College of Engineering | ADDC Experiential Learning (III Sem, ACY 2026-27) | Academic Simulation Only"
        fp.font.name = "Calibri"; fp.font.size = Pt(11); fp.font.color.rgb = C_GRAY
        pg = slide.shapes.add_textbox(Inches(12.2), Inches(7.08), Inches(0.8), Inches(0.32))
        pp = pg.text_frame.paragraphs[0]; pp.alignment = PP_ALIGN.RIGHT
        pp.text = str(num); pp.font.name = "Calibri"; pp.font.size = Pt(12); pp.font.bold = True; pp.font.color.rgb = C_NAVY

    def add_bullets(slide, left, top, width, height, items, fs=18):
        tb = slide.shapes.add_textbox(left, top, width, height)
        tf = tb.text_frame; tf.word_wrap = True
        for i, item in enumerate(items):
            p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
            p.text = f"•  {item}"
            p.font.name = "Calibri"; p.font.size = Pt(fs); p.font.color.rgb = C_DARK
            p.space_after = Pt(10)

    def add_table_slide(slide, rows, left, top, width, height, col_widths=None, fs=13):
        shape = slide.shapes.add_table(len(rows), len(rows[0]), left, top, width, height)
        tbl = shape.table
        if col_widths:
            for idx, w in enumerate(col_widths):
                tbl.columns[idx].width = w
        for r, row in enumerate(rows):
            for c, val in enumerate(row):
                cell = tbl.cell(r, c)
                cell.vertical_anchor = MSO_ANCHOR.MIDDLE
                cell.fill.solid()
                cell.fill.fore_color.rgb = C_NAVY if r == 0 else (C_BG if r % 2 == 1 else C_WHITE)
                p = cell.text_frame.paragraphs[0]
                p.text = str(val); p.font.name = "Calibri"; p.font.size = Pt(fs)
                p.font.bold = (r == 0)
                p.font.color.rgb = C_WHITE if r == 0 else C_DARK

    # Slide 1: Title Slide
    s1 = prs.slides.add_slide(blank)
    bg = s1.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0), Inches(0), Inches(13.333), Inches(7.5))
    bg.fill.solid(); bg.fill.fore_color.rgb = C_NAVY; bg.line.fill.background()
    stripe = s1.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0), Inches(5.85), Inches(13.333), Inches(0.10))
    stripe.fill.solid(); stripe.fill.fore_color.rgb = C_AMBER; stripe.line.fill.background()
    if os.path.exists(LOGO_PATH):
        s1.shapes.add_picture(LOGO_PATH, Inches(0.7), Inches(0.55), width=Inches(1.55))
    tb = s1.shapes.add_textbox(Inches(2.5), Inches(0.7), Inches(10.0), Inches(1.2))
    p = tb.text_frame.paragraphs[0]
    p.text = "RV COLLEGE OF ENGINEERING, BENGALURU – 560059"
    p.font.name = "Calibri"; p.font.size = Pt(22); p.font.bold = True; p.font.color.rgb = C_AMBER
    p2 = tb.text_frame.add_paragraph()
    p2.text = "Analysis and Design of Digital Circuits (ADDC) — Experiential Learning (III Semester, ACY 2026-27)"
    p2.font.name = "Calibri"; p2.font.size = Pt(15); p2.font.color.rgb = C_WHITE

    tb2 = s1.shapes.add_textbox(Inches(0.8), Inches(2.4), Inches(11.7), Inches(2.8))
    tf2 = tb2.text_frame; tf2.word_wrap = True
    t1 = tf2.paragraphs[0]
    t1.text = "Dual-Algorithm Critical Congenital Heart Disease (CCHD)\nPulse-Oximetry Screening Engine"
    t1.font.name = "Calibri"; t1.font.size = Pt(34); t1.font.bold = True; t1.font.color.rgb = C_WHITE
    t2 = tf2.add_paragraph(); t2.space_before = Pt(16)
    t2.text = "Theme: Digital Systems & Hardware Logic Design   |   Verilog-2001 & AMD Vivado 2026.1 XSim"
    t2.font.name = "Calibri"; t2.font.size = Pt(18); t2.font.color.rgb = C_AMBER
    t3 = tf2.add_paragraph(); t3.space_before = Pt(22)
    t3.text = "Academic Digital Circuit Demonstration — Not a Clinically Validated Medical Device"
    t3.font.name = "Calibri"; t3.font.size = Pt(13); t3.font.italic = True; t3.font.color.rgb = RGBColor(0xCB, 0xD5, 0xE0)

    tb3 = s1.shapes.add_textbox(Inches(0.8), Inches(6.10), Inches(11.7), Inches(0.9))
    p3 = tb3.text_frame.paragraphs[0]
    p3.text = "Team: P Sujith Kumar (1RV25EC126)  |  Pallavi M C (1RV25EC127)  |  Pavan K (1RV25EC128)"
    p3.font.name = "Calibri"; p3.font.size = Pt(16); p3.font.bold = True; p3.font.color.rgb = C_WHITE
    p4 = tb3.text_frame.add_paragraph()
    p4.text = "Department of Electronics & Communication Engineering (ECE)"
    p4.font.name = "Calibri"; p4.font.size = Pt(14); p4.font.color.rgb = C_AMBER

    # Slide 2: Team / Student Details
    s2 = prs.slides.add_slide(blank); add_header(s2, "Team Members & Project Details", 2)
    add_table_slide(s2, [
        ["Sl. No.", "Name", "USN", "Department", "Course / Semester"],
        ["01", "P Sujith Kumar", "1RV25EC126", "ECE", "ADDC — III Semester (ACY 2026-27)"],
        ["02", "Pallavi M C", "1RV25EC127", "ECE", "ADDC — III Semester (ACY 2026-27)"],
        ["03", "Pavan K", "1RV25EC128", "ECE", "ADDC — III Semester (ACY 2026-27)"]
    ], Inches(0.8), Inches(1.5), Inches(11.7), Inches(2.3),
        [Inches(1.1), Inches(2.6), Inches(2.2), Inches(1.6), Inches(4.2)], fs=15)
    add_bullets(s2, Inches(0.8), Inches(4.2), Inches(11.7), Inches(2.5), [
        "Project Title: Dual-Algorithm Critical Congenital Heart Disease (CCHD) Pulse-Oximetry Screening Engine",
        "GitHub Repository (Public): https://github.com/Pavan-K-2007/cchd-dual-algorithm-screening-engine",
        "Scope: Full digital logic design, independent Moore FSMs, synthesizable Verilog-2001 RTL, and Vivado XSim verification."
    ], fs=17)

    # Slide 3: Presentation Outline
    s3 = prs.slides.add_slide(blank); add_header(s3, "Presentation Outline", 3)
    add_bullets(s3, Inches(0.9), Inches(1.4), Inches(5.6), Inches(5.2), [
        "1. Introduction & Clinical Screening Context",
        "2. Problem Definition & Objectives",
        "3. Verified Algorithm Comparison (2011 vs. 2025 AAP)",
        "4. Modular Digital System Architecture",
        "5. Combinational Logic & Minimized Boolean Equations",
    ], fs=20)
    add_bullets(s3, Inches(6.8), Inches(1.4), Inches(5.8), Inches(5.2), [
        "6. Independent 9-State Moore FSM Design",
        "7. Verilog-2001 RTL Implementation (10 Modules)",
        "8. Vivado 2026.1 XSim Verification & Waveforms",
        "9. Inter-Algorithm Divergence Results (46/46 PASS)",
        "10. Conclusions, Future Scope & References",
    ], fs=20)

    # Slide 4: Introduction
    s4 = prs.slides.add_slide(blank); add_header(s4, "Introduction & Clinical Background", 4)
    add_bullets(s4, Inches(0.8), Inches(1.4), Inches(11.7), Inches(5.2), [
        "Newborn CCHD pulse-oximetry screening compares preductal oxygen saturation (Right Hand, R) with postductal saturation (Either Foot, F).",
        "Original 2011 AAP Standard (Kemper et al.): Passed if EITHER site >= 95% with |R - F| <= 3%; permitted up to 2 retests (3 total screens).",
        "Updated 2025 AAP Standard (Oster et al., Jan 2025; CDC): Requires BOTH sites >= 95% with |R - F| <= 3%; permits only 1 retest (2 total screens).",
        "ADDC Engineering Goal: Translate both clinical decision rules into independent, synthesizable digital hardware circuits and compare them live in simulation.",
        "Disclaimer: Strictly an academic digital circuit demonstration — NOT a clinically validated medical device."
    ], fs=18)

    # Slide 5: Problem Definition & Objectives
    s5 = prs.slides.add_slide(blank); add_header(s5, "Problem Definition & Objectives", 5)
    add_bullets(s5, Inches(0.8), Inches(1.35), Inches(5.7), Inches(5.4), [
        "Problem Statement: Design a hardware-oriented dual-algorithm digital screening engine in Verilog-2001 that independently executes 2011 and 2025 AAP CCHD rules on 7-bit unsigned SpO2 inputs.",
        "Must detect invalid inputs (>100%), compute |R - F| without overflow, handle multi-measurement retests via a parameterized timer, and flag outcome divergence."
    ], fs=17)
    add_bullets(s5, Inches(6.8), Inches(1.35), Inches(5.7), Inches(5.4), [
        "Objective 1: Validate exact thresholds & boundary rules from AAP/CDC sources.",
        "Objective 2: Derive minimized gate-level Boolean equations & truth tables.",
        "Objective 3: Build two independent Moore FSMs with separate counters.",
        "Objective 4: Implement 10 synthesizable Verilog-2001 RTL modules.",
        "Objective 5: Verify Categories A–F (46/46 PASS) in AMD Vivado 2026.1 XSim."
    ], fs=17)

    # Slide 6: 2011 vs 2025 Algorithm Comparison
    s6 = prs.slides.add_slide(blank); add_header(s6, "Verified Algorithm Comparison: 2011 AAP vs. 2025 AAP", 6)
    add_table_slide(s6, [
        ["Criterion", "Algorithm 1 (2011 AAP)", "Algorithm 2 (2025 AAP)", "Hardware Difference"],
        ["Immediate FAIL", "R < 90% OR F < 90%", "R < 90% OR F < 90%", "Same <90 comparator flag"],
        ["PASS Site Rule", "EITHER site >= 95%", "BOTH sites >= 95%", "OR gate vs. AND gate"],
        ["PASS Diff Rule", "|R - F| <= 3%", "|R - F| <= 3%", "Same D <= 3 comparator"],
        ["Indeterminate / RETEST", "Both 90–94% OR D > 3%", "Either 90–94% OR D > 3%", "Diverges when 1 site is 92–94%"],
        ["Permitted Retests", "Up to 2 retests (3 screens)", "1 retest only (2 screens)", "Separate counters (MAX=2 vs 1)"],
        ["Retest Interval", "1 hour clinical wait", "1 hour clinical wait", "Parameterized timer_counter"],
    ], Inches(0.6), Inches(1.4), Inches(12.1), Inches(4.9),
        [Inches(2.5), Inches(3.2), Inches(3.2), Inches(3.2)], fs=14)

    # Slide 7: System Architecture
    s7 = prs.slides.add_slide(blank); add_header(s7, "Modular Digital System Architecture (cchd_top)", 7)
    if os.path.exists(ARCH_IMG):
        s7.shapes.add_picture(ARCH_IMG, Inches(0.75), Inches(1.15), width=Inches(11.8))

    # Slide 8: Combinational Logic & Minimized Boolean Equations
    s8 = prs.slides.add_slide(blank); add_header(s8, "Combinational Logic & Minimized Boolean Equations", 8)
    add_table_slide(s8, [
        ["Circuit Block", "Binary Constant / Method", "Minimized Gate-Level Boolean Equation"],
        ["Input Range > 100", "100 = 7'b110_0100", "X_gt_100 = b6 & b5 & (b4 | b3 | (b2 & (b1 | b0)))"],
        ["Abs. Diff |R - F|", "2x 7-bit 2's-Comp Sub + MUX", "DIFF = C7 ? (R + ~F + 1) : (F + ~R + 1)"],
        ["SpO2 >= 95 / < 95", "95 = 7'b101_1111", "X_ge_95 = b6 & (b5 | (b4 & b3 & b2 & b1 & b0))"],
        ["SpO2 >= 90 / < 90", "90 = 7'b101_1010", "X_ge_90 = b6 & (b5 | (b4 & b3 & (b2 | b1)))"],
        ["Diff > 3 / <= 3", "3 = 7'b000_0011", "D_gt_3 = d6 | d5 | d4 | d3 | d2  (5-input OR)"],
        ["Alg 1 PASS (2011)", "OR gate on >=95 flags", "PASS_1 = ~(L_R | L_F) & (H_R | H_F) & D_le_3"],
        ["Alg 2 PASS (2025)", "AND gate on >=95 flags", "PASS_2 = ~(L_R | L_F) & (H_R & H_F) & D_le_3"],
    ], Inches(0.55), Inches(1.35), Inches(12.2), Inches(5.3),
        [Inches(2.5), Inches(3.2), Inches(6.5)], fs=14)

    # Slide 9: Independent Moore FSM Design
    s9 = prs.slides.add_slide(blank); add_header(s9, "Independent 9-State Moore FSM Design", 9)
    if os.path.exists(FSM_IMG):
        s9.shapes.add_picture(FSM_IMG, Inches(0.65), Inches(1.2), width=Inches(12.0))

    # Slide 10: Verilog-2001 RTL Module Hierarchy
    s10 = prs.slides.add_slide(blank); add_header(s10, "Synthesizable Verilog-2001 RTL Implementation", 10)
    add_table_slide(s10, [
        ["Module", "File", "Type", "Key Hardware Features"],
        ["A", "input_interface.v", "Comb + Seq", "Gate-level >100 check + 7-bit D-FF input registers"],
        ["B", "spo2_difference.v", "Comb", "Dual 7-bit subtractors + 2:1 MUX (zero overflow)"],
        ["C", "threshold_comparator.v", "Comb", "Parallel <90, <95, >=95, >3, <=3 comparators"],
        ["D", "algorithm_2011.v", "Moore FSM", "Independent 2011 engine (OR gate, MAX_RETESTS=2)"],
        ["E", "algorithm_updated.v", "Moore FSM", "Independent 2025 engine (AND gate, MAX_RETESTS=1)"],
        ["F + Tmr", "control_unit.v, timer_counter.v", "Seq FSM", "8-state coordinator, MODE latch, parameterized timer"],
        ["G & H", "comparison_unit.v, output_decoder.v", "Comb", "Match/Divergence flags + LEDs + dual 7-seg BCD"],
    ], Inches(0.55), Inches(1.3), Inches(12.2), Inches(5.3),
        [Inches(1.2), Inches(3.6), Inches(1.6), Inches(5.8)], fs=14)

    # Slide 11: Tools & Simulation Methodology
    s11 = prs.slides.add_slide(blank); add_header(s11, "Tools Used & Vivado 2026.1 Verification Methodology", 11)
    add_bullets(s11, Inches(0.8), Inches(1.4), Inches(11.7), Inches(5.2), [
        "HDL Standard: Strict Synthesizable Verilog-2001 (separate combinational/sequential blocks, non-blocking <=, zero latches).",
        "Simulator: AMD Vivado 2026.1 XSim (xvlog, xelab, xsim) — compiled all 10 RTL modules with ZERO warnings.",
        "Unit Verification: Standalone testbenches tb_algorithm_2011.v (10/10 PASS) and tb_algorithm_updated.v (6/6 PASS).",
        "System Verification: tb_cchd_top.v (30/30 PASS) across Categories A–F (Clear PASS, Imm. FAIL, RETEST, Boundaries, Repeated Measurements, Invalid Inputs, Reset, Mode Isolation).",
        "Timing Abstraction: Clinical 1-hour retest wait modeled via parameterized WAIT_CYCLES = 6 in simulation.",
        "FPGA Readiness: Switch/button/LED/7-segment top-level ports ready for Digilent Basys 3 / Nexys A7."
    ], fs=17)

    # Slide 12: Waveform 1 (Combinational Divergence)
    s12 = prs.slides.add_slide(blank); add_header(s12, "Vivado XSim Waveform 1: Combinational Divergence (94 / 96)", 12)
    if os.path.exists(WF1_IMG):
        s12.shapes.add_picture(WF1_IMG, Inches(0.75), Inches(1.15), width=Inches(11.8))

    # Slide 13: Waveform 2 (Sequential Divergence)
    s13 = prs.slides.add_slide(blank); add_header(s13, "Vivado XSim Waveform 2: Sequential Retest Divergence", 13)
    if os.path.exists(WF2_IMG):
        s13.shapes.add_picture(WF2_IMG, Inches(0.75), Inches(1.15), width=Inches(11.8))

    # Slide 14: Complete Verification Results (46/46 PASS)
    s14 = prs.slides.add_slide(blank); add_header(s14, "Verification Summary: 46 / 46 Passed (0 Failed)", 14)
    add_table_slide(s14, [
        ["Test Suite / Category", "Key Test Vectors", "Alg 1 (2011)", "Alg 2 (2025)", "Result"],
        ["tb_algorithm_2011 (Unit)", "PASS, FAIL, Boundaries, 2 Retests", "10 / 10 PASS", "—", "PASS"],
        ["tb_algorithm_updated (Unit)", "PASS, FAIL, 94/96, 1 Retest Limit", "—", "6 / 6 PASS", "PASS"],
        ["Cat A & B (PASS / Imm FAIL)", "98/97, 96/96, 95/98 | 89/98, 98/89, 85/86", "PASS / FAIL", "PASS / FAIL", "6 / 6 PASS"],
        ["Cat C & D (Comb. Diverge)", "94/96 (D=2), 95/92 (D=3), 90, 94, 95, D=4", "PASS on 94/96 & 95/92", "RETEST (DIFF=1)", "10 / 10 PASS"],
        ["Cat E (Seq. Divergence)", "93/93 -> 92/92 -> 96/96; 93->92->91", "RETEST -> PASS (R1=2)", "FAIL locked (R2=1)", "8 / 8 PASS"],
        ["Cat F (Faults, Reset, Mode)", "RH=101, F=127, No Valid, Reset, Mode 01/10", "ERROR / Isolated", "ERROR / Isolated", "6 / 6 PASS"],
    ], Inches(0.55), Inches(1.35), Inches(12.2), Inches(5.2),
        [Inches(2.8), Inches(3.8), Inches(2.1), Inches(2.1), Inches(1.4)], fs=13)

    # Slide 15: Conclusion & Future Scope
    s15 = prs.slides.add_slide(blank); add_header(s15, "Conclusion, Deliverables & Future Scope", 15)
    add_bullets(s15, Inches(0.8), Inches(1.4), Inches(5.7), Inches(5.2), [
        "Conclusion: Both 2011 and 2025 AAP CCHD algorithms were translated into independent, latch-free digital circuits.",
        "Verified 100% pass rate (46/46) on AMD Vivado 2026.1 XSim with zero RTL warnings.",
        "Clearly demonstrated both combinational (OR vs. AND) and sequential (2 vs. 1 retest) hardware divergence.",
        "Deliverables: 10 RTL modules, 3 testbenches, VCD waveforms, RVCE Report, PPT, A2 Poster, Viva Q&A."
    ], fs=17)
    add_bullets(s15, Inches(6.8), Inches(1.4), Inches(5.7), Inches(5.2), [
        "Future Scope:",
        "Synthesize and deploy cchd_top onto Digilent Basys 3 / Nexys A7 FPGA with live switches and 7-segment displays.",
        "Add UART telemetry output for real-time screening state logging.",
        "Add digital moving-average filtering for noisy SpO2 streams in academic hardware testbeds."
    ], fs=17)

    # Slide 16: References
    s16 = prs.slides.add_slide(blank); add_header(s16, "References", 16)
    add_bullets(s16, Inches(0.8), Inches(1.45), Inches(11.7), Inches(5.2), [
        "[1] A. R. Kemper et al., \"Strategies for Implementing Screening for Critical Congenital Heart Disease,\" Pediatrics, vol. 128, no. 5, pp. e1259–e1267, Nov. 2011.",
        "[2] M. E. Oster, N. M. Pinto, A. K. Pramanik et al. (AAP), \"Newborn Screening for Critical Congenital Heart Disease: A New Algorithm and Other Updated Recommendations,\" Pediatrics, vol. 155, no. 1, art. e2024069667, Jan. 2025.",
        "[3] Centers for Disease Control and Prevention (CDC), \"Clinical Screening and Diagnosis for Critical Congenital Heart Defects (CCHDs),\" https://www.cdc.gov/heart-defects/hcp/screening/.",
        "[4] IEEE Std 1364-2001, IEEE Standard Verilog Hardware Description Language, 2001.",
        "[5] M. M. Mano and M. D. Ciletti, Digital Design: With an Introduction to the Verilog HDL, 6th ed., Pearson, 2018."
    ], fs=16)

    prs.save(pptx_path)
    print("Generated:", pptx_path)


# =============================================================================
# 3. RVCE MAIN EL A2 PORTRAIT POSTER (PDF — 420 mm x 594 mm)
# =============================================================================
def build_poster_a2():
    poster_path = "documentation/CCHD_Screening_Engine_EL_Poster_A2.pdf"
    W, H = A2  # 420 mm x 594 mm (1190.55 x 1683.78 pt)
    c = rl_canvas.Canvas(poster_path, pagesize=A2)
    c.setTitle("Dual-Algorithm CCHD Pulse-Oximetry Screening Engine - RVCE A2 Poster")

    NAVY = colors.HexColor("#1F3864")
    BORDER = colors.HexColor("#1F4E79")
    GOLD_TXT = colors.HexColor("#9E6B15")
    GOLD_BAR = colors.HexColor("#FFC000")
    BG_PAGE = colors.HexColor("#EEF3F8")
    WHITE = colors.white
    DARK = colors.HexColor("#1A202C")

    # Subtle light page background
    c.setFillColor(BG_PAGE)
    c.rect(0, 0, W, H, fill=1, stroke=0)

    M = 11 * mm
    # --- HEADER BOX (Matches RVCE EL_Poster_Light_Adaptive_Solar_Panel_FINAL_A2.pdf) ---
    hdr_h = 68 * mm
    hdr_y = H - M - hdr_h
    c.setFillColor(WHITE)
    c.setStrokeColor(BORDER)
    c.setLineWidth(2.4)
    c.rect(M, hdr_y, W - 2 * M, hdr_h, fill=1, stroke=1)

    if os.path.exists(LOGO_PATH):
        c.drawImage(LOGO_PATH, M + 6 * mm, hdr_y + 5 * mm, width=58 * mm, height=58 * mm, mask="auto")

    # Center text
    cx = W / 2 - 4 * mm
    c.setFillColor(NAVY)
    c.setFont("Helvetica-Bold", 24)
    c.drawCentredString(cx, hdr_y + 53 * mm, "RV College of Engineering, Bengaluru – 560059.")

    c.setFillColor(GOLD_TXT)
    c.setFont("Helvetica-Bold", 20)
    c.drawCentredString(cx, hdr_y + 37 * mm, "Title: Dual-Algorithm CCHD Pulse-Oximetry Screening Engine")

    c.setFillColor(DARK)
    c.setFont("Times-Roman", 15)
    c.drawCentredString(cx, hdr_y + 24 * mm, "P Sujith Kumar  |  Pallavi M C  |  Pavan K")
    c.setFont("Times-Bold", 14)
    c.drawCentredString(cx, hdr_y + 15 * mm, "1RV25EC126  |  1RV25EC127  |  1RV25EC128  (Dept. of ECE, III Sem ADDC)")
    c.setFont("Times-Italic", 11)
    c.drawCentredString(cx, hdr_y + 6 * mm, "Academic Digital Circuit Demonstration — Not a Clinically Validated Medical Device")

    # Right side motto + Theme
    rx = W - M - 40 * mm
    c.setFillColor(NAVY)
    c.setFont("Times-Italic", 15)
    c.drawCentredString(rx, hdr_y + 54 * mm, "Go, change the world")
    c.setFillColor(GOLD_TXT)
    c.setFont("Helvetica-Bold", 17)
    c.drawCentredString(rx, hdr_y + 34 * mm, "Theme: Digital")
    c.drawCentredString(rx, hdr_y + 24 * mm, "Systems &")
    c.drawCentredString(rx, hdr_y + 14 * mm, "ADDC (VLSI)")

    # Helper to draw a gold-header RVCE poster panel
    def draw_panel(x, y_top, w, h, title):
        bar_h = 13 * mm
        # Body box
        c.setFillColor(WHITE)
        c.setStrokeColor(BORDER)
        c.setLineWidth(1.6)
        c.rect(x, y_top - h, w, h, fill=1, stroke=1)
        # Gold header bar
        c.setFillColor(GOLD_BAR)
        c.rect(x, y_top - bar_h, w, bar_h, fill=1, stroke=1)
        c.setFillColor(NAVY)
        c.setFont("Helvetica-Bold", 18)
        c.drawCentredString(x + w / 2, y_top - bar_h + 3.6 * mm, title)
        return y_top - bar_h - 4 * mm  # starting content Y

    def draw_para(text, x, y, w, fs=12.5, leading=16, bold=False):
        st = ParagraphStyle("P", fontName="Times-Bold" if bold else "Times-Roman",
                            fontSize=fs, leading=leading, textColor=DARK, alignment=TA_JUSTIFY)
        p = Paragraph(text, st)
        pw, ph = p.wrap(w, 200 * mm)
        p.drawOn(c, x, y - ph)
        return y - ph - 3 * mm

    col_gap = 7 * mm
    col_w = (W - 2 * M - col_gap) / 2
    lx = M
    rx_col = M + col_w + col_gap
    top_y = hdr_y - 6 * mm
    pad = 5 * mm

    # ================= LEFT COLUMN =================
    # 1. Introduction
    y = draw_panel(lx, top_y, col_w, 64 * mm, "Introduction")
    y = draw_para("• Newborn Critical Congenital Heart Disease (CCHD) screening evaluates preductal (Right Hand) and postductal (Foot) oxygen saturation (SpO2) readings.", lx + pad, y, col_w - 2 * pad)
    y = draw_para("• The 2011 AAP algorithm passes if <b>either</b> site is >=95% (diff <=3%) with up to <b>2 retests</b>; the updated Jan 2025 AAP algorithm requires <b>both</b> sites >=95% with only <b>1 retest</b>.", lx + pad, y, col_w - 2 * pad)
    y = draw_para("• This ADDC project translates both protocols into two completely independent synthesizable Verilog-2001 digital hardware engines.", lx + pad, y, col_w - 2 * pad)

    # 2. Problem Definition
    y2_top = top_y - 68 * mm
    y = draw_panel(lx, y2_top, col_w, 56 * mm, "Problem Definition")
    y = draw_para("<b>Clear statement of the problem:</b>", lx + pad, y, col_w - 2 * pad)
    y = draw_para("Clinical screening rules are typically implemented in software or manual charts rather than deterministic hardware. The challenge is to design a modular, latch-free digital circuit that independently evaluates 2011 and 2025 AAP rules on 7-bit unsigned SpO2 inputs, rejects invalid readings (>100%), manages timed retests, and detects inter-algorithm divergence.", lx + pad, y, col_w - 2 * pad)

    # 3. Objectives
    y3_top = y2_top - 60 * mm
    y = draw_panel(lx, y3_top, col_w, 66 * mm, "Objectives")
    y = draw_para("• Validate exact clinical thresholds and boundary conditions from AAP (2011, 2025) and CDC guidance.", lx + pad, y, col_w - 2 * pad)
    y = draw_para("• Derive minimized gate-level Boolean equations for range check (>100), absolute difference |R - F|, and comparators (<90, >=95, >3).", lx + pad, y, col_w - 2 * pad)
    y = draw_para("• Design two independent 9-state Moore FSMs with separate retest counters (MAX=2 vs. MAX=1) and a parameterized retest timer.", lx + pad, y, col_w - 2 * pad)
    y = draw_para("• Verify all 6 test categories (A–F) in AMD Vivado 2026.1 XSim and prove both combinational and sequential divergence.", lx + pad, y, col_w - 2 * pad)

    # 4. Methodology & Hardware Architecture
    y4_top = y3_top - 70 * mm
    meth_h = y4_top - M
    y = draw_panel(lx, y4_top, col_w, meth_h, "Methodology & Digital Architecture")
    if os.path.exists(ARCH_IMG):
        c.drawImage(ARCH_IMG, lx + 4 * mm, y - 104 * mm, width=col_w - 8 * mm, height=104 * mm, preserveAspectRatio=True)
        y -= 106 * mm
    if os.path.exists(FSM_IMG):
        c.drawImage(FSM_IMG, lx + 4 * mm, y - 88 * mm, width=col_w - 8 * mm, height=88 * mm, preserveAspectRatio=True)
        y -= 91 * mm
    y = draw_para("<b>Minimized Gate-Level Equations:</b> X&gt;100 = b6&amp;b5&amp;(b4|b3|b2(b1|b0));  X&gt;=95 = b6&amp;(b5|b4b3b2b1b0);  D&gt;3 = d6|d5|d4|d3|d2.  <b>Alg 1 PASS</b> uses an <b>OR gate</b> (R&gt;=95 | F&gt;=95); <b>Alg 2 PASS</b> uses an <b>AND gate</b> (R&gt;=95 &amp; F&gt;=95).", lx + pad, y, col_w - 2 * pad, fs=11.5, leading=14.5)

    # ================= RIGHT COLUMN =================
    # 1. Tools Used
    y = draw_panel(rx_col, top_y, col_w, 72 * mm, "Tools & Techniques Used")
    half_w = (col_w - 3 * pad) / 2
    y_l = draw_para("<b>Hardware Modules (Verilog-2001)</b><br/>• Module A: input_interface (&gt;100 check)<br/>• Module B: spo2_difference (|R - F|)<br/>• Module C: threshold_comparator<br/>• Modules D &amp; E: Independent 2011 &amp; 2025 Moore FSMs<br/>• Modules F, G, H: control_unit, timer, comparison_unit, output_decoder", rx_col + pad, y, half_w, fs=11.5, leading=14.5)
    y_r = draw_para("<b>Software &amp; Verification</b><br/>• AMD Vivado 2026.1 XSim (xvlog, xelab, xsim)<br/>• 3 self-checking testbenches<br/>• VCD waveform capture &amp; analysis<br/>• GitHub version control<br/>• FPGA-ready for Basys 3 / Nexys A7", rx_col + 2 * pad + half_w, y, half_w, fs=11.5, leading=14.5)

    # 2. Results and Discussions
    yr2_top = top_y - 76 * mm
    res_h = 266 * mm
    y = draw_panel(rx_col, yr2_top, col_w, res_h, "Results and Discussions (Vivado 2026.1 XSim)")
    if os.path.exists(WF1_IMG):
        c.drawImage(WF1_IMG, rx_col + 4 * mm, y - 94 * mm, width=col_w - 8 * mm, height=94 * mm, preserveAspectRatio=True)
        y -= 96 * mm
    y = draw_para("<b>Combinational Divergence (RH=94, FOOT=96, D=2):</b> Alg 1 (2011) immediately outputs <b>PASS</b> (FOOT&gt;=95), while Alg 2 (2025) outputs <b>RETEST</b> (RH&lt;95), asserting <b>OUTCOME_DIFF = 1</b>. Alg 1 locks its PASS while Alg 2 completes Retest 1.", rx_col + pad, y, col_w - 2 * pad, fs=11.5, leading=14.5)

    if os.path.exists(WF2_IMG):
        c.drawImage(WF2_IMG, rx_col + 4 * mm, y - 94 * mm, width=col_w - 8 * mm, height=94 * mm, preserveAspectRatio=True)
        y -= 96 * mm
    y = draw_para("<b>Sequential Divergence (93/93 → 92/92 → 96/96):</b> After Retest 1, Alg 2 exhausts its single retest and locks in <b>FAIL</b> (R2=1), whereas Alg 1 remains in <b>RETEST</b> (R1=1&lt;2) and reaches <b>PASS</b> on Retest 2 (R1=2).", rx_col + pad, y, col_w - 2 * pad, fs=11.5, leading=14.5)
    y = draw_para("<b>Full Verification Matrix:</b> <b>46 / 46 PASSED (0 FAILED)</b> — tb_algorithm_2011 (10/10), tb_algorithm_updated (6/6), tb_cchd_top Categories A–F (30/30), zero RTL compiler warnings.", rx_col + pad, y, col_w - 2 * pad, fs=11.5, leading=14.5)

    # 3. Conclusions
    yr3_top = yr2_top - res_h - 4 * mm
    y = draw_panel(rx_col, yr3_top, col_w, 48 * mm, "Conclusions")
    y = draw_para("• Successfully designed and verified a dual-algorithm CCHD pulse-oximetry screening engine in synthesizable Verilog-2001.", rx_col + pad, y, col_w - 2 * pad, fs=12, leading=15)
    y = draw_para("• Confirmed strict hardware independence and reproduced both combinational and sequential divergence between the 2011 and 2025 AAP protocols.", rx_col + pad, y, col_w - 2 * pad, fs=12, leading=15)

    # 4. Outcome of the work
    yr4_top = yr3_top - 52 * mm
    y = draw_panel(rx_col, yr4_top, col_w, 36 * mm, "Outcome of the work")
    y = draw_para("• Complete public GitHub repository with 10 Verilog-2001 modules, 3 testbenches, Vivado XSim automation scripts, VCD waveforms, traceability matrix, and FPGA-ready I/O.", rx_col + pad, y, col_w - 2 * pad, fs=12, leading=15)

    # 5. References
    yr5_top = yr4_top - 40 * mm
    ref_h = yr5_top - M
    y = draw_panel(rx_col, yr5_top, col_w, ref_h, "References")
    y = draw_para("[1] A. R. Kemper et al., \"Strategies for Implementing Screening for Critical Congenital Heart Disease,\" <i>Pediatrics</i>, vol. 128, no. 5, pp. e1259–e1267, 2011.", rx_col + pad, y, col_w - 2 * pad, fs=11, leading=13.5)
    y = draw_para("[2] M. E. Oster et al. (AAP), \"Newborn Screening for Critical Congenital Heart Disease: A New Algorithm and Other Updated Recommendations,\" <i>Pediatrics</i>, vol. 155, no. 1, e2024069667, Jan. 2025.", rx_col + pad, y, col_w - 2 * pad, fs=11, leading=13.5)
    y = draw_para("[3] CDC, \"Clinical Screening and Diagnosis for Critical Congenital Heart Defects (CCHDs),\" cdc.gov/heart-defects/hcp/screening/.", rx_col + pad, y, col_w - 2 * pad, fs=11, leading=13.5)

    c.showPage()
    c.save()
    print("Generated:", poster_path)


if __name__ == "__main__":
    build_report()
    build_presentation()
    build_poster_a2()
    print("All Phase 7 RVCE Main EL deliverables generated successfully!")
