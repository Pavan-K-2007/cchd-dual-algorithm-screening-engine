# ==============================================================================
# XDC Constraints: AllAboutFPGA EDGE Artix-7 Development Board (XC7A35T-1FTG256)
# Top Module:      cchd_fpga_top
# ==============================================================================

# 1. System Clock (50 MHz Onboard Oscillator @ N11)
set_property -dict { PACKAGE_PIN N11 IOSTANDARD LVCMOS33 } [get_ports { CLK_50MHZ }];
create_clock -add -name sys_clk_50m -period 20.00 -waveform {0 10} [get_ports { CLK_50MHZ }];

# 2. 16 Slide Switches in STRICT PHYSICAL RIGHT-TO-LEFT ORDER (verified from PCB photo)
# SW[6:0]   (1st..7th from right)  -> FOOT_SPO2[6:0]
# SW[13:7]  (8th..14th from right) -> RH_SPO2[6:0]
# SW[15:14] (15th..16th from right)-> MODE[1:0]
set_property -dict { PACKAGE_PIN L5  IOSTANDARD LVCMOS33 } [get_ports { SW[0] }];  # 1st from right (SW3)
set_property -dict { PACKAGE_PIN L4  IOSTANDARD LVCMOS33 } [get_ports { SW[1] }];  # 2nd from right (SW4)
set_property -dict { PACKAGE_PIN M4  IOSTANDARD LVCMOS33 } [get_ports { SW[2] }];  # 3rd from right (SW5)
set_property -dict { PACKAGE_PIN M2  IOSTANDARD LVCMOS33 } [get_ports { SW[3] }];  # 4th from right (SW6)
set_property -dict { PACKAGE_PIN M1  IOSTANDARD LVCMOS33 } [get_ports { SW[4] }];  # 5th from right (SW7)
set_property -dict { PACKAGE_PIN N3  IOSTANDARD LVCMOS33 } [get_ports { SW[5] }];  # 6th from right (SW8)
set_property -dict { PACKAGE_PIN N2  IOSTANDARD LVCMOS33 } [get_ports { SW[6] }];  # 7th from right (SW9)
set_property -dict { PACKAGE_PIN N1  IOSTANDARD LVCMOS33 } [get_ports { SW[7] }];  # 8th from right (SW10)
set_property -dict { PACKAGE_PIN P1  IOSTANDARD LVCMOS33 } [get_ports { SW[8] }];  # 9th from right (SW11)
set_property -dict { PACKAGE_PIN P4  IOSTANDARD LVCMOS33 } [get_ports { SW[9] }];  # 10th from right (SW12)
set_property -dict { PACKAGE_PIN T8  IOSTANDARD LVCMOS33 } [get_ports { SW[10] }]; # 11th from right (SW13)
set_property -dict { PACKAGE_PIN R8  IOSTANDARD LVCMOS33 } [get_ports { SW[11] }]; # 12th from right (SW15)
set_property -dict { PACKAGE_PIN N6  IOSTANDARD LVCMOS33 } [get_ports { SW[12] }]; # 13th from right (SW17)
set_property -dict { PACKAGE_PIN T7  IOSTANDARD LVCMOS33 } [get_ports { SW[13] }]; # 14th from right (SW14)
set_property -dict { PACKAGE_PIN P8  IOSTANDARD LVCMOS33 } [get_ports { SW[14] }]; # 15th from right (SW16)
set_property -dict { PACKAGE_PIN M6  IOSTANDARD LVCMOS33 } [get_ports { SW[15] }]; # 16th from right (SW18)

# 3. User Push Buttons (Active-High with Internal Pulldown)
set_property -dict { PACKAGE_PIN M14 IOSTANDARD LVCMOS33 PULLDOWN true } [get_ports { BTN_START }];   # Center (SW22)
set_property -dict { PACKAGE_PIN K13 IOSTANDARD LVCMOS33 PULLDOWN true } [get_ports { BTN_SAMPLE }];  # Top    (SW21)
set_property -dict { PACKAGE_PIN L14 IOSTANDARD LVCMOS33 PULLDOWN true } [get_ports { BTN_RESET }];   # Bottom (SW23)
set_property -dict { PACKAGE_PIN L13 IOSTANDARD LVCMOS33 PULLDOWN true } [get_ports { BTN_DISP }];    # Right  (SW20)

# 4. 16 User LEDs (Right-to-Left: LED[0]=D3 .. LED[15]=D18)
set_property -dict { PACKAGE_PIN J3  IOSTANDARD LVCMOS33 } [get_ports { LED[0] }];  # Alg1 PASS
set_property -dict { PACKAGE_PIN H3  IOSTANDARD LVCMOS33 } [get_ports { LED[1] }];  # Alg1 RETEST
set_property -dict { PACKAGE_PIN J1  IOSTANDARD LVCMOS33 } [get_ports { LED[2] }];  # Alg1 FAIL
set_property -dict { PACKAGE_PIN K1  IOSTANDARD LVCMOS33 } [get_ports { LED[3] }];  # Alg2 PASS
set_property -dict { PACKAGE_PIN L3  IOSTANDARD LVCMOS33 } [get_ports { LED[4] }];  # Alg2 RETEST
set_property -dict { PACKAGE_PIN L2  IOSTANDARD LVCMOS33 } [get_ports { LED[5] }];  # Alg2 FAIL
set_property -dict { PACKAGE_PIN K3  IOSTANDARD LVCMOS33 } [get_ports { LED[6] }];  # BOTH_PASS
set_property -dict { PACKAGE_PIN K2  IOSTANDARD LVCMOS33 } [get_ports { LED[7] }];  # BOTH_RETEST
set_property -dict { PACKAGE_PIN K5  IOSTANDARD LVCMOS33 } [get_ports { LED[8] }];  # BOTH_FAIL
set_property -dict { PACKAGE_PIN P6  IOSTANDARD LVCMOS33 } [get_ports { LED[9] }];  # OUTCOME_DIFF
set_property -dict { PACKAGE_PIN R7  IOSTANDARD LVCMOS33 } [get_ports { LED[10] }]; # READY_FOR_SAMPLE
set_property -dict { PACKAGE_PIN R6  IOSTANDARD LVCMOS33 } [get_ports { LED[11] }]; # WAITING_RETEST (D15)
set_property -dict { PACKAGE_PIN T5  IOSTANDARD LVCMOS33 } [get_ports { LED[12] }]; # SESSION_DONE
set_property -dict { PACKAGE_PIN R5  IOSTANDARD LVCMOS33 } [get_ports { LED[13] }]; # ERROR_FLAG
set_property -dict { PACKAGE_PIN T10 IOSTANDARD LVCMOS33 } [get_ports { LED[14] }]; # MODE[0]
set_property -dict { PACKAGE_PIN T9  IOSTANDARD LVCMOS33 } [get_ports { LED[15] }]; # MODE[1]

# 5. 4-Digit Common-Anode 7-Segment Display (Active-Low Segments & Anodes)
# Verified AllAboutFPGA EDGE Artix-7 segment order: A=G2, B=G1, C=H5, D=H4, E=J5, F=J4, G=H2, DP=H1
set_property -dict { PACKAGE_PIN G2 IOSTANDARD LVCMOS33 } [get_ports { SEG[0] }]; # A
set_property -dict { PACKAGE_PIN G1 IOSTANDARD LVCMOS33 } [get_ports { SEG[1] }]; # B
set_property -dict { PACKAGE_PIN H5 IOSTANDARD LVCMOS33 } [get_ports { SEG[2] }]; # C
set_property -dict { PACKAGE_PIN H4 IOSTANDARD LVCMOS33 } [get_ports { SEG[3] }]; # D
set_property -dict { PACKAGE_PIN J5 IOSTANDARD LVCMOS33 } [get_ports { SEG[4] }]; # E
set_property -dict { PACKAGE_PIN J4 IOSTANDARD LVCMOS33 } [get_ports { SEG[5] }]; # F
set_property -dict { PACKAGE_PIN H2 IOSTANDARD LVCMOS33 } [get_ports { SEG[6] }]; # G
set_property -dict { PACKAGE_PIN H1 IOSTANDARD LVCMOS33 } [get_ports { SEG[7] }]; # DP

# Digit Anodes: Digit 1 (Leftmost)=F2, Digit 2=E1, Digit 3=G5, Digit 4 (Rightmost)=G4
set_property -dict { PACKAGE_PIN G4 IOSTANDARD LVCMOS33 } [get_ports { AN[0] }];  # Rightmost Digit 0
set_property -dict { PACKAGE_PIN G5 IOSTANDARD LVCMOS33 } [get_ports { AN[1] }];  # Digit 1
set_property -dict { PACKAGE_PIN E1 IOSTANDARD LVCMOS33 } [get_ports { AN[2] }];  # Digit 2
set_property -dict { PACKAGE_PIN F2 IOSTANDARD LVCMOS33 } [get_ports { AN[3] }];  # Leftmost Digit 3

# 6. Bitstream & Configuration Properties
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
