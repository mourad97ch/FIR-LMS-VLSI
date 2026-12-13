param([switch]$Netlist)
$ErrorActionPreference='Stop'
$bin='C:/Xilinx/Vivado/2022.2/bin'
Push-Location $PSScriptRoot
try {
    if ($Netlist) {
        & "$bin/xvlog.bat" -sv -d NETLIST a2_tb.sv A2_VHDL_funcsim.v "$bin/../data/verilog/src/glbl.v"
        if ($LASTEXITCODE) { throw 'Netlist compilation failed' }
        & "$bin/xelab.bat" a2_tb glbl -L unisims_ver -L unimacro_ver -L secureip -s A2_netlist
        $snapshot='A2_netlist'
    } else {
        & "$bin/xvhdl.bat" --2008 a2_rla.vhd
        if ($LASTEXITCODE) { throw 'VHDL compilation failed' }
        & "$bin/xvlog.bat" -sv a2_tb.sv
        if ($LASTEXITCODE) { throw 'Testbench compilation failed' }
        & "$bin/xelab.bat" a2_tb -s A2_RTL
        $snapshot='A2_RTL'
    }
    if ($LASTEXITCODE) { throw 'Elaboration failed' }
    & "$bin/xsim.bat" $snapshot -runall -log "$snapshot.log"
    if ($LASTEXITCODE -or !(Select-String -LiteralPath "$snapshot.log" -SimpleMatch 'A2 PASS:')) {
        throw 'A2 comparison failed'
    }
    Move-Item -Force A2_RTL_observations.csv "${snapshot}_samples.csv"
} finally {
    Pop-Location
}
