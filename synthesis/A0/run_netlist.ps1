param(
    [Parameter(Mandatory)][string]$Netlist,
    [Parameter(Mandatory)][string]$WorkDirectory,
    [string]$VivadoBin = 'C:\Xilinx\Vivado\2022.2\bin'
)

$ErrorActionPreference = 'Stop'
$env:PROCESSOR_ARCHITECTURE = 'AMD64'
$netlistPath = (Resolve-Path -LiteralPath $Netlist).Path
$work = (Resolve-Path -LiteralPath $WorkDirectory).Path
$bench = Join-Path $PSScriptRoot 'A0_netlist_tb.vhd'

Push-Location -LiteralPath $work
try {
    & (Join-Path $VivadoBin 'xvhdl.bat') --2008 $netlistPath $bench
    if ($LASTEXITCODE) { throw 'A0 VHDL compilation failed' }
    & (Join-Path $VivadoBin 'xelab.bat') -L unisim -L unimacro -L secureip work.a0_netlist_tb -s a0_vhdl_check
    if ($LASTEXITCODE) { throw 'A0 VHDL elaboration failed' }
    & (Join-Path $VivadoBin 'xsim.bat') a0_vhdl_check -runall -log a0_vhdl_check.log
    if ($LASTEXITCODE -or !(Select-String -LiteralPath a0_vhdl_check.log -SimpleMatch 'A0_NETLIST_VALIDATION_PASS' -Quiet)) {
        throw 'A0 VHDL simulation failed'
    }
} finally {
    Pop-Location
}
