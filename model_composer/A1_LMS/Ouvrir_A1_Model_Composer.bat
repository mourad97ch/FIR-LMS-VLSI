@echo off
setlocal
set "A1_MATLAB=D:\MATLAB\R2021b"
if not exist "%A1_MATLAB%\bin\matlab.exe" set "A1_MATLAB=C:\Program Files\MATLAB\R2021b"
if not exist "%A1_MATLAB%\bin\matlab.exe" (
  echo MATLAB R2021b introuvable : adapter A1_MATLAB dans ce fichier.
  pause
  exit /b 1
)
cd /d "%~dp0"
call C:\Xilinx\Model_Composer\2022.2\bin\model_composer.bat -matlab "%A1_MATLAB%" -r ouvrir_A1
endlocal
