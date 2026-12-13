$ErrorActionPreference='Stop'
$rtlFolder=Join-Path $PSScriptRoot 'rtl'
$toolFolder='C:\Xilinx\Vivado\2022.2\bin'
Push-Location $rtlFolder
try {
    & (Join-Path $toolFolder 'xvlog.bat') --sv a1_netlist_tb.sv ..\vivado_direct\A1_VHDL_funcsim.v 'C:\Xilinx\Vivado\2022.2\data\verilog\src\glbl.v'
    if($LASTEXITCODE -ne 0){throw 'Netlist compilation failed'}
    & (Join-Path $toolFolder 'xelab.bat') a1_netlist_tb glbl -L unisims_ver -L unimacro_ver -L secureip -s a1_netlist_check
    if($LASTEXITCODE -ne 0){throw 'Netlist elaboration failed'}
    & (Join-Path $toolFolder 'xsim.bat') a1_netlist_check -runall -log a1_netlist_check.log
    if($LASTEXITCODE -ne 0){throw 'Netlist simulation failed'}
    if(-not (Select-String -LiteralPath a1_netlist_check.log -Pattern 'A1_NETLIST_PASS_DEMO_NOT_OFFICIAL' -Quiet)){throw 'PASS marker missing'}
} finally {Pop-Location}
