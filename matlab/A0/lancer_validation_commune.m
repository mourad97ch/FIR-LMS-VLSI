root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
folder=fullfile(root,'synthesis','A0','common_regenerated');
if ~isfolder(folder),mkdir(folder);end
diary(fullfile(folder,'validation_MATLAB_MC.txt'));
try
 xmcStart;
 valider_A0_jeu_commun;
 diary off;
 exit(0);
catch err
 disp(getReport(err,'extended','hyperlinks','off'));
 diary off;
 exit(1);
end
