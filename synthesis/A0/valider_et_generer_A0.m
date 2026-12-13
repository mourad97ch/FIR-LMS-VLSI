function valider_et_generer_A0
% Run inside MATLAB R2021b launched through official Model Composer 2022.2.
here=fileparts(mfilename('fullpath'));
project=fileparts(fileparts(here));
addpath(fullfile(project,'matlab','A0'));
metrics=valider_A0_Lab_A2;
assert(metrics.Emax==0 && metrics.MAE==0 && metrics.MSE==0);
generer_A0;
disp('Ensuite lancer valider_timing_A0.tcl dans Vivado batch.');
end
