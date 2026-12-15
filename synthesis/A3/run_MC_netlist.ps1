$ErrorActionPreference='Stop'
$env:PROCESSOR_ARCHITECTURE='AMD64'
$proof=Join-Path $PSScriptRoot 'MC_regenerated'
$run=Join-Path $env:TEMP 'GEI1064_A3_MC_netlist'
New-Item -ItemType Directory -Force -Path $run | Out-Null
foreach($name in @('A3_MC_netlist_tb.sv','A3_MC_funcsim.v','vectors.txt')) {
    Copy-Item -LiteralPath (Join-Path $proof $name) -Destination $run -Force
}
Push-Location $run
try {
    $bin='C:\Xilinx\Vivado\2022.2\bin'
    & (Join-Path $bin 'xvlog.bat') --sv A3_MC_netlist_tb.sv A3_MC_funcsim.v 'C:\Xilinx\Vivado\2022.2\data\verilog\src\glbl.v'
    if($LASTEXITCODE -ne 0){throw 'Compilation netlist MC A3 en echec'}
    & (Join-Path $bin 'xelab.bat') A3_MC_netlist_tb glbl -L unisims_ver -L unimacro_ver -L secureip -s a3_mc_netlist_check
    if($LASTEXITCODE -ne 0){throw 'Elaboration netlist MC A3 en echec'}
    & (Join-Path $bin 'xsim.bat') a3_mc_netlist_check -runall -log A3_MC_netlist_check.log
    if($LASTEXITCODE -ne 0){throw 'Simulation netlist MC A3 en echec'}
    if(-not(Select-String -LiteralPath A3_MC_netlist_check.log -SimpleMatch 'A3_MC_NETLIST_PASS_REFERENCE' -Quiet)){throw 'Marqueur PASS absent'}
    foreach($name in @('A3_MC_netlist_results.csv','A3_MC_netlist_check.log')) {
        Copy-Item -LiteralPath $name -Destination $proof -Force
    }
} finally {Pop-Location}
