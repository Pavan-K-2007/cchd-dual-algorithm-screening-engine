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

set dev [lindex [get_hw_devices xc7a35t*] 0]
if {$dev eq ""} {
    error "No Artix-7 (xc7a35t) FPGA detected! Ensure the EDGE Artix-7 USB cable is connected and powered ON."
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
