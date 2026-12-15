function generer_A3_MC
% Generation native MC sur une copie temporaire du modele valide.
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
runDir=fullfile(tempdir,'GEI1064_A3_MC');
if ~isfolder(runDir),mkdir(runDir);end
name='A3_RLA_Retimed';
copyfile(fullfile(root,'model_composer','A3_Retiming',[name '.slx']),fullfile(runDir,[name '.slx']));
old=pwd;cleanup=onCleanup(@()cd(old));cd(runDir);
load_system([name '.slx']);open_system(name);
mw=get_param(name,'ModelWorkspace');
for v={'Ts','Tbase','Ns','x_project','d_project','A1_source'}
 assignin('base',v{1},evalin(mw,v{1}));
end
hub=[name '/Model_Composer_Hub'];dut=[name '/A3_RLA_DUT'];
netlist=strrep(fullfile(runDir,'netlist'),'\','/');
set_param(hub,'TargetDirectory',netlist);
vmchub_set_param(hub,dut,'CodeDirectory',netlist);
vmchub_set_param(hub,dut,'HardwareDescription','VHDL');
vmchub_set_param(hub,dut,'PerformAnalysis','Post Synthesis');
vmchub_set_param(hub,dut,'AnalyzerType','Timing');
save_system(name);sim(name);
vmcGenerate(name);
files=dir(fullfile(netlist,'**','*.dcp'));
fid=fopen(fullfile(root,'synthesis','A3','MC_regenerated','native_checkpoints.txt'),'w');
for k=1:numel(files),fprintf(fid,'%s\n',fullfile(files(k).folder,files(k).name));end
fclose(fid);
assert(~isempty(files),'Aucun checkpoint natif genere');
fprintf('A3_MC_GENERATION_COMPLETE\n');
end
