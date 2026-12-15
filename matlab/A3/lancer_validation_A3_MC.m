root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
out=fullfile(root,'synthesis','A3','MC_regenerated');if ~isfolder(out),mkdir(out);end
diary(fullfile(out,'validation_MC.txt'));
try
 xmcStart;load_system('hdlBasic');addpath(fullfile(root,'matlab','A3'));
 valider_A3_ModelComposer;diary off;exit(0);
catch err
 disp(getReport(err,'extended','hyperlinks','off'));diary off;exit(1);
end
