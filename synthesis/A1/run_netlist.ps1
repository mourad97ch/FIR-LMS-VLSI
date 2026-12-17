param([string]$VivadoBin = 'C:\Xilinx\Vivado\2022.2\bin')

$ErrorActionPreference = 'Stop'
$rtl = Join-Path $PSScriptRoot 'rtl'
$output = Join-Path $PSScriptRoot 'vivado_direct'
& (Join-Path $rtl 'run_vhdl_netlist.ps1') `
  -Netlist (Join-Path $output 'A1_VHDL_funcsim.vhd') `
  -Vectors (Join-Path $rtl 'vectors.txt') `
  -WorkDirectory (Join-Path $output 'simulation_vhdl') `
  -VivadoBin $VivadoBin
