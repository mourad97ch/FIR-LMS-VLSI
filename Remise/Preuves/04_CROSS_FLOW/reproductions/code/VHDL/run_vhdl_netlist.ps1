param(
    [Parameter(Mandatory)][string]$Netlist,
    [Parameter(Mandatory)][string]$Vectors,
    [Parameter(Mandatory)][string]$WorkDirectory,
    [string]$VivadoBin = 'C:\Xilinx\Vivado\2022.2\bin'
)

$ErrorActionPreference = 'Stop'
$netlistPath = (Resolve-Path -LiteralPath $Netlist).Path
$vectorsPath = (Resolve-Path -LiteralPath $Vectors).Path
$benchPath = Join-Path $PSScriptRoot 'a1_netlist_tb.vhd'
New-Item -ItemType Directory -Path $WorkDirectory -Force | Out-Null
$work = (Resolve-Path -LiteralPath $WorkDirectory).Path
$folderVectors = Join-Path $work 'vectors.txt'
if ($vectorsPath -ne $folderVectors) {
    Copy-Item -LiteralPath $vectorsPath -Destination $folderVectors -Force
}

Push-Location -LiteralPath $work
try {
    & (Join-Path $VivadoBin 'xvhdl.bat') --2008 $netlistPath $benchPath
    if ($LASTEXITCODE -ne 0) { throw 'VHDL compilation failed' }

    & (Join-Path $VivadoBin 'xelab.bat') -L unisim -L unimacro -L secureip work.a1_netlist_tb -s a1_netlist_vhdl
    if ($LASTEXITCODE -ne 0) { throw 'VHDL elaboration failed' }

    & (Join-Path $VivadoBin 'xsim.bat') a1_netlist_vhdl -runall -log a1_netlist_vhdl.log
    if ($LASTEXITCODE -ne 0) { throw 'VHDL simulation failed' }
    if (-not (Select-String -LiteralPath a1_netlist_vhdl.log -Pattern 'A1_NETLIST_PASS_REFERENCE' -Quiet)) {
        throw 'VHDL simulation PASS marker missing'
    }
} finally {
    Pop-Location
}
