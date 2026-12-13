$ErrorActionPreference='Stop'
$runFolder=Join-Path $PSScriptRoot 'MC_regenerated'
$toolFolder='C:\Xilinx\Vivado\2022.2\bin'
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'rtl\vectors.txt') -Destination (Join-Path $runFolder 'vectors.txt') -Force
Push-Location $runFolder
try {
    & (Join-Path $toolFolder 'xvlog.bat') --sv A1_MC_netlist_tb.sv A1_MC_funcsim.v 'C:\Xilinx\Vivado\2022.2\data\verilog\src\glbl.v'
    if($LASTEXITCODE -ne 0){throw 'MC netlist compilation failed'}
    & (Join-Path $toolFolder 'xelab.bat') A1_MC_netlist_tb glbl -L unisims_ver -L unimacro_ver -L secureip -s a1_mc_netlist_check
    if($LASTEXITCODE -ne 0){throw 'MC netlist elaboration failed'}
    & (Join-Path $toolFolder 'xsim.bat') a1_mc_netlist_check -runall -log A1_MC_netlist_check.log
    if($LASTEXITCODE -ne 0){throw 'MC netlist simulation failed'}
    if(-not (Select-String -LiteralPath A1_MC_netlist_check.log -Pattern 'A1_MC_NETLIST_PASS_REFERENCE' -Quiet)){throw 'MC PASS marker absent'}
} finally {Pop-Location}
