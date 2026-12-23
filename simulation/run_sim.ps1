# Run all Verilog-2001 unit and top-level simulations with Icarus Verilog
$ErrorActionPreference = "Stop"

$iverilog = "iverilog"
$vvp      = "vvp"

if (Test-Path "C:\iverilog\bin\iverilog.exe") {
    $iverilog = "C:\iverilog\bin\iverilog.exe"
    $vvp      = "C:\iverilog\bin\vvp.exe"
} elseif (Test-Path "$env:LOCALAPPDATA\iverilog\bin\iverilog.exe") {
    $iverilog = "$env:LOCALAPPDATA\iverilog\bin\iverilog.exe"
    $vvp      = "$env:LOCALAPPDATA\iverilog\bin\vvp.exe"
}

New-Item -ItemType Directory -Force -Path "simulation" | Out-Null

Write-Host "`n[1/3] Compiling and running tb_algorithm_2011..." -ForegroundColor Cyan
& $iverilog -g2001 -Wall -o simulation/sim_alg_2011.vvp `
    rtl/spo2_difference.v `
    rtl/threshold_comparator.v `
    rtl/algorithm_2011.v `
    testbench/tb_algorithm_2011.v
& $vvp simulation/sim_alg_2011.vvp

Write-Host "`n[2/3] Compiling and running tb_algorithm_updated..." -ForegroundColor Cyan
& $iverilog -g2001 -Wall -o simulation/sim_alg_updated.vvp `
    rtl/spo2_difference.v `
    rtl/threshold_comparator.v `
    rtl/algorithm_updated.v `
    testbench/tb_algorithm_updated.v
& $vvp simulation/sim_alg_updated.vvp

Write-Host "`n[3/3] Compiling and running tb_cchd_top (Full Suite A-F)..." -ForegroundColor Cyan
& $iverilog -g2001 -Wall -o simulation/sim_cchd_top.vvp `
    rtl/input_interface.v `
    rtl/spo2_difference.v `
    rtl/threshold_comparator.v `
    rtl/algorithm_2011.v `
    rtl/algorithm_updated.v `
    rtl/timer_counter.v `
    rtl/control_unit.v `
    rtl/comparison_unit.v `
    rtl/output_decoder.v `
    rtl/cchd_top.v `
    testbench/tb_cchd_top.v
& $vvp simulation/sim_cchd_top.vvp

Write-Host "`nAll simulations completed. VCD waveforms generated in simulation/." -ForegroundColor Green
