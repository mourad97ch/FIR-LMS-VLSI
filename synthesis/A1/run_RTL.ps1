$ErrorActionPreference='Stop'
$rtlFolder=Join-Path $PSScriptRoot 'rtl'
$toolFolder='C:\Xilinx\Vivado\2022.2\bin'
Push-Location $rtlFolder
try {
    & (Join-Path $toolFolder 'xvhdl.bat') --2008 a1_lms.vhd a1_lms_tb.vhd
    if($LASTEXITCODE -ne 0){throw 'VHDL compilation failed'}
    & (Join-Path $toolFolder 'xelab.bat') a1_lms_tb -s a1_rtl_check
    if($LASTEXITCODE -ne 0){throw 'Elaboration failed'}
    & (Join-Path $toolFolder 'xsim.bat') a1_rtl_check -runall -log a1_rtl_check.log
    if($LASTEXITCODE -ne 0){throw 'Simulation failed'}
    if(-not (Select-String -LiteralPath a1_rtl_check.log -Pattern 'A1_RTL_PASS_DEMO_NOT_OFFICIAL' -Quiet)){throw 'PASS marker missing'}
} finally {Pop-Location}
