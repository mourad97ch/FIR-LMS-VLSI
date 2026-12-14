$ErrorActionPreference='Stop'
$env:PROCESSOR_ARCHITECTURE='AMD64'
$proof=Join-Path $PSScriptRoot 'MC_regenerated'
$run=Join-Path $env:TEMP 'GEI1064_A2_MC_netlist'
New-Item -ItemType Directory -Force -Path $run | Out-Null
foreach($name in @('A2_MC_netlist_tb.sv','A2_MC_funcsim.v','vectors.txt')) {
    Copy-Item -LiteralPath (Join-Path $proof $name) -Destination $run -Force
}
Push-Location $run
try {
    $bin='C:\Xilinx\Vivado\2022.2\bin'
    & (Join-Path $bin 'xvlog.bat') --sv A2_MC_netlist_tb.sv A2_MC_funcsim.v 'C:\Xilinx\Vivado\2022.2\data\verilog\src\glbl.v'
    if($LASTEXITCODE -ne 0){throw 'Compilation netlist MC A2 en echec'}
    & (Join-Path $bin 'xelab.bat') A2_MC_netlist_tb glbl -L unisims_ver -L unimacro_ver -L secureip -s a2_mc_netlist_check
    if($LASTEXITCODE -ne 0){throw 'Elaboration netlist MC A2 en echec'}
    & (Join-Path $bin 'xsim.bat') a2_mc_netlist_check -runall -log A2_MC_netlist_check.log
    if($LASTEXITCODE -ne 0){throw 'Simulation netlist MC A2 en echec'}
    if(-not(Select-String -LiteralPath A2_MC_netlist_check.log -SimpleMatch 'A2_MC_NETLIST_PASS_REFERENCE' -Quiet)){throw 'Marqueur PASS absent'}
    foreach($name in @('A2_MC_netlist_results.csv','A2_MC_netlist_check.log')) {
        Copy-Item -LiteralPath $name -Destination $proof -Force
    }
} finally {Pop-Location}
