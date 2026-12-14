@echo off
setlocal
set PROCESSOR_ARCHITECTURE=AMD64
cd /d "%~dp0"
call "C:\Xilinx\Model_Composer\2022.2\bin\model_composer.bat" -matlab "C:\Program Files\MATLAB\R2021b" -r lancer_validation_commune
endlocal
