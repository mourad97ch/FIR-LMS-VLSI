function generer_A0
% Generation Model Composer et analyse post-synthese, sans modifier A0.
assert(strcmp(version('-release'),'2021b'),'MATLAB R2021b requis');
here=fileparts(mfilename('fullpath'));
oldDir=pwd; restoreDir=onCleanup(@()cd(oldDir)); %#ok<NASGU>
project=fileparts(fileparts(here));
runDir=fullfile(tempdir,'GEI1064_A0_behavioral');
if ~isfolder(runDir), mkdir(runDir); end
netlist=fullfile(runDir,'netlist');
source=fullfile(project,'model_composer','A0_FIR','A0_FIR.slx');
copyfile(source,fullfile(runDir,'A0_FIR.slx'));
cd(runDir);
load_system(fullfile(runDir,'A0_FIR.slx')); open_system('A0_FIR');
% Le generateur evalue certains parametres du banc dans le base workspace.
% Cette copie reste limitee a la session de construction isolee.
mw=get_param('A0_FIR','ModelWorkspace');
for v={'Ts','Tbase','Ns','w','x_project'}
    assignin('base',v{1},evalin(mw,v{1}));
end
hub='A0_FIR/Model_Composer_Hub'; dut='A0_FIR/FIR_5_taps';
vmchub_set_param(hub,'A0_FIR','SelectHardware','xc7k160tfbg676-3');
vmchub_set_param(hub,dut,'SelectSubsystem',1);
vmchub_set_param(hub,'A0_FIR','CodeDirectory',strrep(netlist,'\','/'));
vmchub_set_param(hub,dut,'CodeDirectory',strrep(netlist,'\','/'));
vmchub_set_param(hub,dut,'FPGAClockPeriod','25');
vmchub_set_param(hub,dut,'SimulinkSystemPeriod','2.5e-8');
vmchub_set_param(hub,dut,'HardwareDescription','VHDL');
vmchub_set_param(hub,dut,'PerformAnalysis','Post Synthesis');
vmchub_set_param(hub,dut,'AnalyzerType','Timing');
save_system('A0_FIR');
fid=fopen(fullfile(here,'build_location.txt'),'w');
fprintf(fid,'%s\n',runDir); fclose(fid);
disp(['A0_BUILD_DIR=' runDir]);
disp('A0_GENERATION_DEBUT');
generationStarted=now;
vmcGenerate('A0_FIR');
disp('A0_GENERATION_RETOUR');
errfile=fullfile(runDir,'A0_FIR_sysgen_error.log');
errinfo=dir(errfile);
if ~isempty(errinfo) && errinfo.datenum >= generationStarted-1/86400
    txt=fileread(errfile);
    if contains(txt,'Sysgen license checkout failed')
        copyfile(errfile,fullfile(here,'A0_generation_error.log'));
        error('A0:LicenceSysGen','Generation bloquee : licence SysGen/Model Composer non trouvee.');
    end
end
generated=dir(fullfile(netlist,'**','*.vhd'));
assert(~isempty(generated),'A0:PasDeHDL','Aucun fichier VHDL genere : consulter les journaux avant la synthese.');
save_system('A0_FIR');
dcps=dir(fullfile(netlist,'ip_catalog','fir_5_taps.runs', ...
    'FIR_5_taps_bd_FIR_5_taps_1_0_synth_1','*.dcp'));
assert(numel(dcps)==1,'A0:CheckpointAbsent','Checkpoint de synthese native absent ou ambigu.');
copyfile(fullfile(dcps(1).folder,dcps(1).name),fullfile(here,'A0_native_synth.dcp'));
end
