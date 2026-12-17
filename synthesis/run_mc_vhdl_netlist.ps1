param(
    [Parameter(Mandatory)][ValidateRange(1,3)][int]$Architecture,
    [Parameter(Mandatory)][string]$Netlist,
    [Parameter(Mandatory)][string]$Vectors,
    [Parameter(Mandatory)][string]$WorkDirectory,
    [string]$VivadoBin = 'C:\Xilinx\Vivado\2022.2\bin'
)

$ErrorActionPreference = 'Stop'
$env:PROCESSOR_ARCHITECTURE = 'AMD64'
$netlistPath = (Resolve-Path -LiteralPath $Netlist).Path
$vectorsPath = (Resolve-Path -LiteralPath $Vectors).Path
$bench = Join-Path $PSScriptRoot 'mc_netlist_tb.vhd'
New-Item -ItemType Directory -Path $WorkDirectory -Force | Out-Null
$work = (Resolve-Path -LiteralPath $WorkDirectory).Path
$inputPath = Join-Path $work 'vectors.txt'
if ($vectorsPath -ne $inputPath) {
    Copy-Item -LiteralPath $vectorsPath -Destination $inputPath -Force
}

Push-Location -LiteralPath $work
try {
    $tops = @("work.a${Architecture}_mc_netlist_tb")
    $libraries = @('-L','unisim','-L','unimacro','-L','secureip')
    if ([IO.Path]::GetExtension($netlistPath) -eq '.v') {
        # Vivado's archived A1 simulation netlist is Verilog.
        $glbl = Join-Path $VivadoBin '../data/verilog/src/glbl.v'
        & (Join-Path $VivadoBin 'xvlog.bat') $netlistPath $glbl
        if ($LASTEXITCODE) { throw 'MC Verilog netlist compilation failed' }
        $tops += 'work.glbl'
        $libraries = @('-L','unisims_ver','-L','unimacro_ver','-L','secureip')
    } else {
        & (Join-Path $VivadoBin 'xvhdl.bat') --2008 $netlistPath
        if ($LASTEXITCODE) { throw 'MC VHDL netlist compilation failed' }
    }
    & (Join-Path $VivadoBin 'xvhdl.bat') --2008 $bench
    if ($LASTEXITCODE) { throw 'MC VHDL testbench compilation failed' }
    $name = "A${Architecture}_MC_netlist_check"
    & (Join-Path $VivadoBin 'xelab.bat') @tops @libraries -s $name
    if ($LASTEXITCODE) { throw 'MC netlist elaboration failed' }
    & (Join-Path $VivadoBin 'xsim.bat') $name -runall -log "$name.log"
    if ($LASTEXITCODE -or !(Select-String -LiteralPath "$name.log" -SimpleMatch "A${Architecture}_MC_NETLIST_PASS_REFERENCE" -Quiet)) {
        throw 'MC netlist simulation failed'
    }
} finally {
    Pop-Location
}
