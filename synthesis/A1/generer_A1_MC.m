function generer_A1_MC(runDir)
% Generation native sur une copie isolee, avec analyse post-synthese.
assert(strcmp(version('-release'),'2021b'),'MATLAB R2021b requis');
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
if nargin<1,runDir=fullfile(tempdir,'GEI1064_A1_MC');end
if ~isfolder(runDir),mkdir(runDir);end
oldDir=pwd;restoreDir=onCleanup(@()cd(oldDir)); %#ok<NASGU>
copyfile(fullfile(root,'model_composer','A1_LMS','A1_LMS.slx'),fullfile(runDir,'A1_LMS.slx'));
cd(runDir);load_system('A1_LMS.slx');
mw=get_param('A1_LMS','ModelWorkspace');
for v={'Ts','Tbase','Ns','x_project','d_project','A1_source'}
    assignin('base',v{1},evalin(mw,v{1}));
end
hub='A1_LMS/Model_Composer_Hub';dut='A1_LMS/DUT_A1';
netlist=strrep(fullfile(runDir,'netlist'),'\','/');
vmchub_set_param(hub,'A1_LMS','CodeDirectory',netlist);
vmchub_set_param(hub,dut,'CodeDirectory',netlist);
vmchub_set_param(hub,dut,'HardwareDescription','VHDL');
vmchub_set_param(hub,dut,'PerformAnalysis','Post Synthesis');
vmchub_set_param(hub,dut,'AnalyzerType','Timing');
save_system('A1_LMS');
fprintf('A1_MC_BUILD_DIRECTORY=%s\n',runDir);
vmcGenerate('A1_LMS');
errorLog=fullfile(runDir,'A1_LMS_sysgen_error.log');
if isfile(errorLog) && contains(fileread(errorLog),'Sysgen license checkout failed')
    error('A1:SysgenLicense','Generation bloquee : licence SysGen/Model Composer absente.');
end
generated=dir(fullfile(netlist,'**','*.vhd'));
assert(~isempty(generated),'A1:NoHDL','Aucun HDL genere : consulter les journaux.');
fprintf('A1_MC_GENERATION_COMPLETE: %d fichiers VHDL\n',numel(generated));
end
