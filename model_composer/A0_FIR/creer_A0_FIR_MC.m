function creer_A0_FIR_MC
% Construction A0 avec les vrais blocs HDL Model Composer 2022.2.
% Donnees locales de verification : non officielles, aucun resultat de synthese.
assert(strcmp(version('-release'),'2021b'),'Utiliser MATLAB R2021b');
here=fileparts(mfilename('fullpath'));
name='A0_FIR_MC';
assert(~bdIsLoaded(name),'Fermer le modele avant de le reconstruire');
load_system('simulink'); load_system('hdlBasic'); load_system('vmcUtilities');
% Hub deja initialise, derive du seul controleur de l'exemple AMD 2022.2.
% Le datapath de cet exemple n'est pas utilise.
template=fullfile(here,'support','A0_Hub_Template.slx');
load_system(template);
new_system(name);
open_system(name);
set_param(name,'SolverType','Fixed-step','Solver','FixedStepDiscrete', ...
    'FixedStep','Tbase','StopTime','(Ns-1)*Ts', ...
    'SaveOutput','off','ReturnWorkspaceOutputs','on');
mw=get_param(name,'ModelWorkspace');
Ts=50e-9; Tbase=25e-9; Ns=2000;
h=[0.5976;0.02873;-0.1360;0.02210;0.00964];
w=round(h*2^14)/2^14;
x=zeros(Ns,1); x(1)=1; x(21)=-1; x(41)=0.5;
assignin(mw,'Ts',Ts); assignin(mw,'Tbase',Tbase);
assignin(mw,'Ns',Ns); assignin(mw,'w',w);
assignin(mw,'x_test',[(0:Ns-1)'*Ts,x]);
add_block('A0_Hub_Template/Model_Composer_Hub',[name '/Model_Composer_Hub'], ...
    'Position',[25 25 105 105]);
set_param([name '/Model_Composer_Hub'],'Tag','genX', ...
    'ExportType','System Generator','xilinxfamily','kintex7', ...
    'ProjDevice','xc7k160tfbg676-3','ProjDevicePart','xc7k160tfbg676-3', ...
    'part','xc7k160t','package','fbg676','speed','-3', ...
    'sysclk_period','25','simulink_period','2.5e-8', ...
    'directory','./netlist_A0');
add_block('simulink/Sources/From Workspace',[name '/Entree_test_local'], ...
    'VariableName','x_test','Interpolate','off', ...
    'OutputAfterFinalValue','Holding final value','Position',[30 240 165 280]);
add_block('simulink/Ports & Subsystems/Subsystem',[name '/FIR_5_taps'], ...
    'Position',[255 210 485 340]);
d=[name '/FIR_5_taps'];
delete_line(d,'In1/1','Out1/1'); delete_block([d '/In1']); delete_block([d '/Out1']);
add_block('simulink/Sources/In1',[d '/x'],'Position',[25 75 55 95]);
add_block('hdlBasic/Gateway In',[d '/Gateway_In_Fix16_14'], ...
    'Position',[85 60 225 110]);
set_param([d '/Gateway_In_Fix16_14'],'arith_type','Signed  (2''s comp)', ...
    'n_bits','16','bin_pt','14','period','5e-8', ...
    'quantization','Round  (unbiased: +/- Inf)','overflow','Saturate', ...
    'timing_constraint','Data Rate');
add_line(d,'x/1','Gateway_In_Fix16_14/1');
signals={'Gateway_In_Fix16_14/1'};
for k=1:4
    b=sprintf('Retard_%d',k);
    add_block('hdlBasic/Delay',[d '/' b], ...
        'latency','1','reg_retiming','off','rst','off','en','off', ...
        'Position',[270+(k-1)*190 60 345+(k-1)*190 110]);
    add_line(d,signals{k},[b '/1'],'autorouting','on');
    signals{k+1}=[b '/1']; %#ok<AGROW>
end
for k=0:4
    p=155+k*190; c=sprintf('w%d_fixe',k); b=sprintf('Produit_%d',k);
    add_block('hdlBasic/Constant',[d '/' c], ...
        'const',num2str(w(k+1),17),'arith_type','Signed (2''s comp)', ...
        'n_bits','16','bin_pt','14','Position',[p 170 p+100 215]);
    add_block('hdlBasic/Mult',[d '/' b], ...
        'precision','Full','latency','0','en','off', ...
        'Position',[p 280 p+90 340]);
    add_line(d,signals{k+1},[b '/1'],'autorouting','on');
    add_line(d,[c '/1'],[b '/2'],'autorouting','on');
end
for k=1:4
    p=345+(k-1)*190; b=sprintf('Somme_%d',k);
    add_block('hdlBasic/AddSub',[d '/' b], ...
          'mode','Addition','precision','Full','latency','0','en','off', ...
          'use_behavioral_HDL','on', ...
        'Position',[p 425 p+90 485]);
    if k==1, previous='Produit_0/1'; else, previous=sprintf('Somme_%d/1',k-1); end
    add_line(d,previous,[b '/1'],'autorouting','on');
    add_line(d,sprintf('Produit_%d/1',k),[b '/2'],'autorouting','on');
end
add_block('hdlBasic/Gateway Out',[d '/Gateway_Out'], ...
    'timing_constraint','Data Rate', ...
    'Position',[1130 430 1260 480]);
add_block('simulink/Sinks/Out1',[d '/y'],'Position',[1310 445 1340 465]);
add_line(d,'Somme_4/1','Gateway_Out/1');
add_line(d,'Gateway_Out/1','y/1');
add_block('simulink/Sinks/To Workspace',[name '/Sortie_MC'], ...
    'VariableName','y_mc','SaveFormat','Timeseries','SampleTime','Ts', ...
    'Position',[600 235 745 275]);
add_block('simulink/Sinks/Scope',[name '/Visualiser_y'], ...
    'Position',[600 325 745 365]);
add_line(name,'Entree_test_local/1','FIR_5_taps/1');
add_line(name,'FIR_5_taps/1','Sortie_MC/1','autorouting','on');
add_line(name,'FIR_5_taps/1','Visualiser_y/1','autorouting','on');
add_block('built-in/Note',[name '/' sprintf(['A0 - FIR Model Composer 2022.2\n' ...
    'Cible : xc7k160tfbg676-3 ; Tclk,target = 25 ns ; Ts = 50 ns.\n' ...
    'Donnees locales de verification ; jeu officiel a confirmer.\n' ...
    'Cinq produits et quatre sommes combinatoires : aucun pipeline ajoute.'])], ...
    'Position',[150 25 900 150]);
add_block('built-in/Note',[d '/' sprintf(['Quatre retards : historique x(n-1) a x(n-4), initialise a zero.\n' ...
    'Entrees et coefficients Fix16,14 ; produits et sommes en pleine precision.\n' ...
    'Tclk = 25 ns : deux cycles de base par echantillon de 50 ns.'])], ...
    'Position',[100 545 1220 620]);
set_param(name,'ShowPortDataTypes','on');
assignin(mw,'A0_status',struct('model_composer',true,'official_dataset',false, ...
    'target_fpga','xc7k160tfbg676-3','target_clock_ns',25, ...
    'sample_period_ns',50,'synthesis_done',false));
save_system(name,fullfile(here,'A0_FIR_MC.slx'));
hub=[name '/Model_Composer_Hub'];
vmchub_set_param(hub,name,'SelectSubsystem',0);
vmchub_set_param(hub,d,'SelectSubsystem',1);
vmchub_set_param(hub,name,'SelectHardware','xc7k160tfbg676-3');
vmchub_set_param(hub,d,'FPGAClockPeriod','25');
vmchub_set_param(hub,d,'SimulinkSystemPeriod','2.5e-8');
save_system(name);
disp('MC_SCHEMA_ENREGISTRE');
set_param(name,'SimulationCommand','update');
out=sim(name);
y=double(out.y_mc.Data(:));
expected=filter(w,1,x);
assert(numel(y)==Ns,'Nombre de sorties MC inattendu');
err1=max(abs(y-expected)); assert(err1==0,'Ecart sur impulsions');
% Verification des signes et des bornes representables.
xb=repmat([-2;2-2^-14;0;-2^-14;2^-14],Ns/5,1);
assignin(mw,'x_test',[(0:Ns-1)'*Ts,xb]);
out=sim(name); yb=double(out.y_mc.Data(:));
err2=max(abs(yb-filter(w,1,xb))); assert(err2==0,'Ecart sur les bornes');
assignin(mw,'x_test',[(0:Ns-1)'*Ts,x]);
save_system(name,fullfile(here,'A0_FIR_MC.slx'));
fid=fopen(fullfile(here,'verification_model_composer.txt'),'w');
assert(fid~=-1);
fprintf(fid,'MATLAB %s\nModel Composer 2022.2 : blocs HDL reels.\n',version);
fprintf(fid,'Jeu local, non officiel. 2000 sorties par essai.\n');
fprintf(fid,'Impulsions : Emax=%.17g ; bornes : Emax=%.17g.\n',err1,err2);
fprintf(fid,'Aucun pipeline ajoute ; latences Mult et AddSub = 0.\n');
fprintf(fid,'Ts=50 ns ; Tclk,target=25 ns ; cible xc7k160tfbg676-3.\n');
fprintf(fid,'Aucune synthese ni validation officielle revendiquee.\n'); fclose(fid);
print(['-s' name],'-dpng','-r130',fullfile(here,'A0_FIR_MC_vue_ensemble.png'));
print(['-s' d],'-dpng','-r130',fullfile(here,'A0_FIR_MC_datapath.png'));
disp('A0_MC_CONSTRUIT_ET_TESTE');
close_system(name,0);
end
