# Run all Verilog-2001 unit and top-level simulations using AMD Vivado XSim
$ErrorActionPreference = "Stop"

$vivadoBin = "C:\AMDDesignTools\2026.1\Vivado\bin"
$xvlog     = Join-Path $vivadoBin "xvlog.bat"
$xelab     = Join-Path $vivadoBin "xelab.bat"
$xsim      = Join-Path $vivadoBin "xsim.bat"

New-Item -ItemType Directory -Force -Path "simulation" | Out-Null
New-Item -ItemType Directory -Force -Path "simulation\xsim_work\simulation" | Out-Null

Push-Location "simulation\xsim_work"
try {
    Write-Host "`n[1/3] Vivado XSim: tb_algorithm_2011" -ForegroundColor Cyan
    & $xvlog ..\..\rtl\spo2_difference.v ..\..\rtl\threshold_comparator.v ..\..\rtl\algorithm_2011.v ..\..\testbench\tb_algorithm_2011.v
    if ($LASTEXITCODE -ne 0) { throw "xvlog failed for tb_algorithm_2011" }
    & $xelab -debug typical tb_algorithm_2011 -s sim_alg_2011
    if ($LASTEXITCODE -ne 0) { throw "xelab failed for tb_algorithm_2011" }
    & $xsim sim_alg_2011 -runall
    if ($LASTEXITCODE -ne 0) { throw "xsim failed for tb_algorithm_2011" }

    Write-Host "`n[2/3] Vivado XSim: tb_algorithm_updated" -ForegroundColor Cyan
    & $xvlog ..\..\rtl\spo2_difference.v ..\..\rtl\threshold_comparator.v ..\..\rtl\algorithm_updated.v ..\..\testbench\tb_algorithm_updated.v
    if ($LASTEXITCODE -ne 0) { throw "xvlog failed for tb_algorithm_updated" }
    & $xelab -debug typical tb_algorithm_updated -s sim_alg_updated
    if ($LASTEXITCODE -ne 0) { throw "xelab failed for tb_algorithm_updated" }
    & $xsim sim_alg_updated -runall
    if ($LASTEXITCODE -ne 0) { throw "xsim failed for tb_algorithm_updated" }

    Write-Host "`n[3/3] Vivado XSim: tb_cchd_top (Full Suite A-F)" -ForegroundColor Cyan
    & $xvlog ..\..\rtl\input_interface.v ..\..\rtl\spo2_difference.v ..\..\rtl\threshold_comparator.v `
             ..\..\rtl\algorithm_2011.v ..\..\rtl\algorithm_updated.v ..\..\rtl\timer_counter.v `
             ..\..\rtl\control_unit.v ..\..\rtl\comparison_unit.v ..\..\rtl\output_decoder.v `
             ..\..\rtl\cchd_top.v ..\..\testbench\tb_cchd_top.v
    if ($LASTEXITCODE -ne 0) { throw "xvlog failed for tb_cchd_top" }
    & $xelab -debug typical tb_cchd_top -s sim_cchd_top
    if ($LASTEXITCODE -ne 0) { throw "xelab failed for tb_cchd_top" }
    & $xsim sim_cchd_top -runall
    if ($LASTEXITCODE -ne 0) { throw "xsim failed for tb_cchd_top" }

    Copy-Item "simulation\*.vcd" "..\" -Force -ErrorAction SilentlyContinue
    Write-Host "`nAll Vivado XSim simulations completed successfully! VCD waveforms copied to simulation/." -ForegroundColor Green
} finally {
    Pop-Location
}
