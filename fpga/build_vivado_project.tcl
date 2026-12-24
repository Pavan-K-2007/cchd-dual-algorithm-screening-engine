# ==============================================================================
# Vivado Automated Build Script for EDGE Artix-7 (xc7a35tftg256-1)
# Creates Vivado project, runs Synthesis, Implementation, Reports & Bitstream.
# ==============================================================================
set proj_name "cchd_edge_artix7"
set proj_dir  "./fpga/vivado_project"
set part_name "xc7a35tftg256-1"

create_project -force $proj_name $proj_dir -part $part_name

# Add all 11 synthesizable Verilog-2001 RTL files
add_files -fileset sources_1 [list \
    ./rtl/input_interface.v \
    ./rtl/spo2_difference.v \
    ./rtl/threshold_comparator.v \
    ./rtl/algorithm_2011.v \
    ./rtl/algorithm_updated.v \
    ./rtl/timer_counter.v \
    ./rtl/control_unit.v \
    ./rtl/comparison_unit.v \
    ./rtl/output_decoder.v \
    ./rtl/cchd_top.v \
    ./rtl/cchd_fpga_top.v \
]

# Add EDGE Artix-7 constraints
add_files -fileset constrs_1 ./fpga/edge_artix7_cchd.xdc

# Add simulation testbench
add_files -fileset sim_1 ./testbench/tb_cchd_top.v

set_property top cchd_fpga_top [current_fileset]
update_compile_order -fileset sources_1

# Run Synthesis
launch_runs synth_1 -jobs 8
wait_on_run synth_1
if {[get_property PROGRESS [get_runs synth_1]] != "100%"} {
    error "ERROR: Synthesis failed!"
}

# Open Synthesized Design & Export Reports
open_run synth_1
report_utilization -file ./fpga/utilization_synth.rpt

# Run Implementation & Bitstream Generation
launch_runs impl_1 -to_step write_bitstream -jobs 8
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] != "100%"} {
    error "ERROR: Implementation / Bitstream generation failed!"
}

open_run impl_1
report_utilization -file ./fpga/utilization_impl.rpt
report_timing_summary -file ./fpga/timing_summary.rpt

# Copy generated bitstream to fpga/ for quick programming
file copy -force "$proj_dir/$proj_name.runs/impl_1/cchd_fpga_top.bit" "./fpga/cchd_fpga_top.bit"
puts "======================================================================"
puts "SUCCESS: Bitstream generated at ./fpga/cchd_fpga_top.bit"
puts "======================================================================"
exit
