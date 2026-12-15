root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(fullfile(root,'synthesis','A3'));
diary(fullfile(root,'synthesis','A3','MC_regenerated','generation_MC.txt'));
try
 xmcStart;generer_A3_MC;diary off;exit(0);
catch err
 disp(getReport(err,'extended','hyperlinks','off'));diary off;exit(1);
end
