param(
    [string]$Netlist = (Join-Path $PSScriptRoot 'MC_regenerated/A1_MC_funcsim.v'),
    [string]$WorkDirectory = (Join-Path $env:TEMP 'GEI1064_A1_VHDL_bench')
)

$ErrorActionPreference = 'Stop'
$vectors = Join-Path $PSScriptRoot 'MC_regenerated/vectors.txt'
& (Join-Path $PSScriptRoot '../run_mc_vhdl_netlist.ps1') -Architecture 1 -Netlist $Netlist -Vectors $vectors -WorkDirectory $WorkDirectory
