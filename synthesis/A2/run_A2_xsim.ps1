param(
    [switch]$Netlist,
    [string]$NetlistPath = (Join-Path $PSScriptRoot 'A2_VHDL_funcsim.vhd'),
    [string]$WorkDirectory = (Join-Path $env:TEMP 'GEI1064_A2_VHDL_RTL'),
    [string]$VivadoBin = 'C:\Xilinx\Vivado\2022.2\bin'
)

$ErrorActionPreference = 'Stop'
$env:PROCESSOR_ARCHITECTURE = 'AMD64'
$rtl = Join-Path $PSScriptRoot 'a2_rla.vhd'
$bench = Join-Path $PSScriptRoot 'a2_tb.vhd'
New-Item -ItemType Directory -Force -Path $WorkDirectory | Out-Null
$work = (Resolve-Path -LiteralPath $WorkDirectory).Path
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'vectors_XSIM.txt') -Destination $work -Force
if ($Netlist) { $NetlistPath = (Resolve-Path -LiteralPath $NetlistPath).Path }

Push-Location -LiteralPath $work
try {
    $sources = @($rtl, $bench)
    if ($Netlist) { $sources = @($rtl, $NetlistPath, $bench) }
    & (Join-Path $VivadoBin 'xvhdl.bat') --2008 @sources
    if ($LASTEXITCODE) { throw 'A2 VHDL compilation failed' }

    $snapshot = 'A2_RTL'
    $top = 'work.a2_tb'
    $arguments = @()
    if ($Netlist) {
        $snapshot = 'A2_netlist'
        $top = 'work.a2_tb_netlist'
        $arguments = @('-L','unisim','-L','unimacro','-L','secureip')
    }
    & (Join-Path $VivadoBin 'xelab.bat') $top @arguments -s $snapshot
    if ($LASTEXITCODE) { throw 'A2 elaboration failed' }
    & (Join-Path $VivadoBin 'xsim.bat') $snapshot -runall -log "$snapshot.log"
    if ($LASTEXITCODE -or !(Select-String -LiteralPath "$snapshot.log" -SimpleMatch 'A2 PASS:' -Quiet)) {
        throw 'A2 comparison failed'
    }
    Move-Item -LiteralPath 'A2_RTL_observations.csv' -Destination "${snapshot}_samples.csv" -Force
} finally {
    Pop-Location
}
