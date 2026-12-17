param(
    [string]$Netlist = (Join-Path $PSScriptRoot 'MC_regenerated/A2_MC_funcsim.vhd'),
    [string]$WorkDirectory = (Join-Path $env:TEMP 'GEI1064_A2_VHDL_bench')
)

$ErrorActionPreference = 'Stop'
$vectors = Join-Path $PSScriptRoot 'MC_regenerated/vectors.txt'
& (Join-Path $PSScriptRoot '../run_mc_vhdl_netlist.ps1') -Architecture 2 -Netlist $Netlist -Vectors $vectors -WorkDirectory $WorkDirectory
