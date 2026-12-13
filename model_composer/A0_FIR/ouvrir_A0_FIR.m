% Lancer ce script par Ouvrir_A0_Model_Composer.bat.
% Le lanceur officiel configure les chemins et les bibliotheques Xilinx.
assert(strcmp(version('-release'),'2021b'),'Ouvrir sous MATLAB R2021b');
xmcStart;
here=fileparts(mfilename('fullpath'));
open_system(fullfile(here,'A0_FIR.slx'));
open_system('A0_FIR/FIR_5_taps');
