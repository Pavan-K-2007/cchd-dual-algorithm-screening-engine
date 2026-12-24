# ==============================================================================
# One-Click FPGA Programmer for EDGE Artix-7 (xc7a35t_0)
# Usage: vivado -mode batch -source fpga/program_fpga.tcl
# ==============================================================================
set bit_file "./fpga/cchd_fpga_top.bit"
if {![file exists $bit_file]} {
    error "Bitstream not found at $bit_file. Run build_vivado_project.tcl first."
}

open_hw_manager
connect_hw_server -allow_non_jtag
open_hw_target
set_property PARAM.FREQUENCY 3000000 [current_hw_target]
refresh_hw_target [current_hw_target]

set all_devs [get_hw_devices]
puts "Detected HW devices: $all_devs"
set dev [lindex [get_hw_devices xc7a50t*] 0]
if {$dev eq ""} {
    set dev [lindex $all_devs 0]
}
if {$dev eq ""} {
    error "No FPGA device detected on JTAG chain! Check POWER ON LED (5V DC adapter / USB power switch)."
}

current_hw_device $dev
refresh_hw_device -update_hw_probes false $dev
set_property PROGRAM.FILE $bit_file $dev
program_hw_devices $dev
refresh_hw_device $dev

puts "======================================================================"
puts "SUCCESS: EDGE Artix-7 FPGA programmed with $bit_file!"
puts "======================================================================"
close_hw_manager
exit
