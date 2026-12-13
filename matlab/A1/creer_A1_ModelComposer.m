function modelFile=creer_A1_ModelComposer(dataset,scope)
% Generateur natif valide sous Vitis Model Composer 2022.2 / MATLAB R2021b.
% Sources API : AMD UG1483 2022.2, API for Programmatic Generation et Convert.
% Les gardes precedant new_system empechent un faux modele MC sous R2025a.
if nargin<2,scope='demo';end
assert(any(strcmp(version('-release'),{'2021a','2021b'})), ...
    'A1:unsupported_matlab','Le flot impose attend MATLAB R2021a/R2021b');
assert(exist('vmchub_set_param','file')~=0,'A1:missing_model_composer', ...
    'Lancer MATLAB depuis Vitis Model Composer 2022.2');
[x,des,cfg,source]=A1_load_dataset(dataset,scope);
here=fileparts(mfilename('fullpath'));root=fileparts(fileparts(here));
folder=fullfile(root,'model_composer','A1_LMS');if ~isfolder(folder),mkdir(folder);end
name='A1_LMS';assert(~bdIsLoaded(name),'A1:model_open','Fermer A1_LMS avant reconstruction');
load_system('simulink');load_system('hdlBasic');load_system('vmcUtilities');
template=fullfile(root,'model_composer','A0_FIR','support','A0_Hub_Template.slx');
assert(isfile(template));load_system(template);new_system(name);
set_param(name,'SolverType','Fixed-step','Solver','FixedStepDiscrete', ...
    'FixedStep','Tbase','StopTime','(Ns-1)*Ts','SaveOutput','off', ...
    'ReturnWorkspaceOutputs','on');
mw=get_param(name,'ModelWorkspace');
assignin(mw,'Ts',cfg.Ts);assignin(mw,'Tbase',cfg.Tbase);assignin(mw,'Ns',cfg.Ns);
assignin(mw,'x_project',[(0:cfg.Ns-1)'*cfg.Ts,x]);
assignin(mw,'d_project',[(0:cfg.Ns-1)'*cfg.Ts,des]);
assignin(mw,'A1_source',source);
add_block('A0_Hub_Template/Model_Composer_Hub',[name '/Model_Composer_Hub'], ...
    'Position',[25 25 105 105]);hub=[name '/Model_Composer_Hub'];
set_param(hub,'Tag','genX','ExportType','System Generator', ...
    'xilinxfamily','kintex7','ProjDevice',cfg.target_fpga, ...
    'ProjDevicePart',cfg.target_fpga,'part','xc7k160t','package','fbg676', ...
    'speed','-3','sysclk_period','25','simulink_period','2.5e-8', ...
    'directory','./netlist_A1');
for id={'x','d'}
    key=id{1};yy=180+110*strcmp(key,'d');
    add_block('simulink/Sources/From Workspace',[name '/' key '_source'], ...
        'VariableName',[key '_project'],'Interpolate','off', ...
        'OutputAfterFinalValue','Holding final value','Position',[30 yy 160 yy+35]);
end
dut=[name '/DUT_A1'];
add_block('simulink/Ports & Subsystems/Subsystem',dut,'Position',[240 180 520 430]);
empty(dut);
for id={'x','d'}
    key=id{1};port=1+strcmp(key,'d');yy=50+100*port;
    add_block('simulink/Sources/In1',[dut '/' key],'Port',num2str(port),'Position',[20 yy 50 yy+20]);
    add_block('hdlBasic/Gateway In',[dut '/GW_' key],'Position',[80 yy-15 210 yy+35]);
    set_param([dut '/GW_' key],'arith_type','Signed  (2''s comp)', ...
        'n_bits','16','bin_pt','14','period','5e-8', ...
        'quantization','Round  (unbiased: +/- Inf)','overflow','Saturate', ...
        'timing_constraint','Data Rate');
    wire(dut,[key '/1'],['GW_' key '/1']);
    wire(name,[key '_source/1'],['DUT_A1/' num2str(port)]);
end
% Historique commun aux chemins FIR et LMS : quatre retards d'echantillon.
taps={'GW_x/1'};
for k=1:4
    block=sprintf('retard_x%d',k);
    add_block('hdlBasic/Delay',[dut '/' block],'latency','1', ...
        'reg_retiming','off','rst','off','en','off', ...
        'Position',[250+130*k 145 320+130*k 190]);
    wire(dut,taps{k},[block '/1']);taps{k+1}=[block '/1'];
end
fir=[dut '/FIR'];add_block('simulink/Ports & Subsystems/Subsystem',fir, ...
    'Position',[400 350 650 650]);empty(fir);
lms=[dut '/Mise_a_jour_LMS'];add_block('simulink/Ports & Subsystems/Subsystem',lms, ...
    'Position',[1000 350 1290 650]);empty(lms);
% Creer les ports dans l'ordre contigu, avant de raccorder les cinq taps.
for k=0:4,inport(fir,sprintf('x%d',k),k+1,25,40+80*k);end
for k=0:4,inport(fir,sprintf('w%d',k),k+6,150,40+80*k);end
for k=0:4,outport(lms,sprintf('w%d_ancien',k),k+1,700,40+140*k);end
for k=0:4,outport(lms,sprintf('w%d_nouveau',k),k+6,700,90+140*k);end
for k=0:4
    mult(fir,sprintf('p%d',k),[320 30+80*k 390 80+80*k]);
    wire(fir,sprintf('x%d/1',k),sprintf('p%d/1',k));
    wire(fir,sprintf('w%d/1',k),sprintf('p%d/2',k));
    wire(dut,taps{k+1},sprintf('FIR/%d',k+1));
    inport(lms,sprintf('x%d',k),k+1,25,40+140*k);
    wire(dut,taps{k+1},sprintf('Mise_a_jour_LMS/%d',k+1));
    mult(lms,sprintf('correction%d',k),[150 30+140*k 230 80+140*k]);
    addition(lms,sprintf('addition_w%d',k),'Addition',[280 30+140*k 360 80+140*k]);
    convert(lms,sprintf('Q_w%d',k),[410 30+140*k 480 80+140*k]);
    state=sprintf('etat_w%d',k);
    add_block('hdlBasic/Delay',[lms '/' state],'latency','1','reg_retiming','off', ...
        'rst','off','en','off','Position',[550 30+140*k 620 80+140*k]);
    wire(lms,sprintf('x%d/1',k),sprintf('correction%d/1',k));
    wire(lms,sprintf('correction%d/1',k),sprintf('addition_w%d/1',k));
    wire(lms,[state '/1'],sprintf('addition_w%d/2',k));
    wire(lms,sprintf('addition_w%d/1',k),sprintf('Q_w%d/1',k));
    wire(lms,sprintf('Q_w%d/1',k),[state '/1']);
    wire(lms,[state '/1'],sprintf('w%d_ancien/1',k));
    wire(lms,sprintf('Q_w%d/1',k),sprintf('w%d_nouveau/1',k));
    wire(dut,sprintf('Mise_a_jour_LMS/%d',k+1),sprintf('FIR/%d',k+6));
end
inport(lms,'mu_e',6,25,800);
for k=0:4,wire(lms,'mu_e/1',sprintf('correction%d/2',k));end
prev='p0/1';
for k=1:4
    b=sprintf('somme%d',k);addition(fir,b,'Addition',[500+120*k 300 580+120*k 350]);
    wire(fir,prev,[b '/1']);wire(fir,sprintf('p%d/1',k),[b '/2']);prev=[b '/1'];
end
outport(fir,'y',1,1150,315);wire(fir,prev,'y/1');
convert(dut,'Q_y',[700 340 780 390]);wire(dut,'FIR/1','Q_y/1');
addition(dut,'soustraction_d_y','Subtraction',[700 440 790 490]);
wire(dut,'GW_d/1','soustraction_d_y/1');wire(dut,'Q_y/1','soustraction_d_y/2');
convert(dut,'Q_e',[820 440 900 490]);wire(dut,'soustraction_d_y/1','Q_e/1');
add_block('hdlBasic/Constant',[dut '/mu'],'const','0.25', ...
    'arith_type','Signed (2''s comp)','n_bits','16','bin_pt','14', ...
    'Position',[720 570 800 615]);
mult(dut,'mu_e',[830 550 910 605]);wire(dut,'mu/1','mu_e/1');wire(dut,'Q_e/1','mu_e/2');
wire(dut,'mu_e/1','Mise_a_jour_LMS/6');
names={'y','e','w0','w1','w2','w3','w4'};
sources={'FIR/1','Q_e/1','Mise_a_jour_LMS/6','Mise_a_jour_LMS/7', ...
    'Mise_a_jour_LMS/8','Mise_a_jour_LMS/9','Mise_a_jour_LMS/10'};
for k=1:7
    key=names{k};yy=80+80*k;
    add_block('hdlBasic/Gateway Out',[dut '/GW_out_' key], ...
        'timing_constraint','Data Rate','Position',[1450 yy 1550 yy+40]);
    outport(dut,key,k,1610,yy+10);wire(dut,sources{k},['GW_out_' key '/1']);
    wire(dut,['GW_out_' key '/1'],[key '/1']);
    add_block('simulink/Sinks/To Workspace',[name '/Export_' key], ...
        'VariableName',[key '_mc'],'SaveFormat','Timeseries','SampleTime','Ts', ...
        'Position',[660 yy 810 yy+35]);
    wire(name,['DUT_A1/' num2str(k)],['Export_' key '/1']);
end
set_param(name,'ShowPortDataTypes','on');
modelFile=fullfile(folder,'A1_LMS.slx');save_system(name,modelFile);
vmchub_set_param(hub,name,'SelectSubsystem',0);
vmchub_set_param(hub,dut,'SelectSubsystem',1);
vmchub_set_param(hub,name,'SelectHardware',cfg.target_fpga);
vmchub_set_param(hub,dut,'FPGAClockPeriod','25');
vmchub_set_param(hub,dut,'SimulinkSystemPeriod','2.5e-8');
set_param(name,'SimulationCommand','update');save_system(name,modelFile);
end
function empty(p)
delete_line(p,'In1/1','Out1/1');delete_block([p '/In1']);delete_block([p '/Out1']);
end
function inport(p,n,index,x,y)
add_block('simulink/Sources/In1',[p '/' n],'Port',num2str(index),'Position',[x y x+30 y+20]);
end
function outport(p,n,index,x,y)
add_block('simulink/Sinks/Out1',[p '/' n],'Port',num2str(index),'Position',[x y x+30 y+20]);
end
function wire(p,a,b)
add_line(p,a,b,'autorouting','on');
end
function mult(p,n,pos)
add_block('hdlBasic/Mult',[p '/' n],'precision','Full','latency','0','en','off','Position',pos);
end
function addition(p,n,mode,pos)
add_block('hdlBasic/AddSub',[p '/' n],'mode',mode,'precision','Full', ...
    'latency','0','en','off','use_behavioral_HDL','on','Position',pos);
end
function convert(p,n,pos)
add_block('hdlBasic/Convert',[p '/' n],'arith_type','Signed  (2''s comp)', ...
    'n_bits','16','bin_pt','14','quantization','Round  (unbiased: +/- Inf)', ...
    'overflow','Saturate','latency','0','Position',pos);
end
