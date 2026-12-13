function modelFile=creer_A2_ModelComposer()
% Clone the committed A1 model into A2; use 2022.2 with MATLAB R2021b.
assert(any(strcmp(version('-release'),{'2021a','2021b'})), ...
    'A2 requires the MATLAB release supported by Model Composer 2022.2.');
assert(exist('vmchub_set_param','file')~=0,'Start MATLAB from Model Composer.');
here=fileparts(mfilename('fullpath')); root=fileparts(fileparts(here));
name='A2_RLA_D1_5_D2_3';
folder=fullfile(root,'model_composer','A2_RLA');
if ~isfolder(folder),mkdir(folder);end
modelFile=fullfile(folder,[name '.slx']);
assert(~isfile(modelFile) && ~bdIsLoaded(name),'Move the previous A2 model before rebuilding.');
copyfile(fullfile(root,'model_composer','A1_LMS','A1_LMS.slx'),modelFile);
try
    load_system(modelFile);
    build(name,root);
    save_system(name,modelFile);
catch exception
    if bdIsLoaded(name),close_system(name,0);end
    delete(modelFile);
    rethrow(exception);
end
end

function build(name,root)
T=readtable(fullfile(root,'data','inputs','common_regenerated','common_inputs.csv'));
mw=get_param(name,'ModelWorkspace');
assignin(mw,'x_project',[T.n*50e-9,T.x]);
assignin(mw,'d_project',[T.n*50e-9,T.d]);
dut=[name '/DUT_A1'];
set_param(dut,'Name','A2_RLA_DUT');
dut=[name '/A2_RLA_DUT'];
lms=[dut '/Mise_a_jour_LMS'];
delete_line(dut,'Q_e/1','mu_e/2');
delay(dut,'D1_erreur_age1','1',[830 505 900 535]);
wire(dut,'Q_e/1','D1_erreur_age1/1');
wire(dut,'D1_erreur_age1/1','mu_e/2');
for k=0:4
    x=sprintf('x%d/1',k); product=sprintf('correction%d/1',k);
    update=sprintf('addition_w%d/1',k);
    state=sprintf('etat_w%d',k);
    row=40+140*k;
    set_param([lms '/' state],'latency','3','Position',[1120 row 1190 row+35]);
    set_param([lms '/correction' num2str(k)],'Position',[260 row 335 row+35]);
    set_param([lms '/addition_w' num2str(k)],'Position',[880 row 950 row+35]);
    set_param([lms '/Q_w' num2str(k)],'Position',[990 row 1050 row+35]);
    set_param([lms '/w' num2str(k) '_ancien'],'Position',[1280 row 1310 row+20]);
    set_param([lms '/w' num2str(k) '_nouveau'],'Position',[1280 row+45 1310 row+65]);
    delete_line(lms,x,product);
    delete_line(lms,product,update);
    xdelay=sprintf('D1_x%d_age1',k);
    delay(lms,xdelay,'1',[145 row 210 row+35]);
    wire(lms,x,[xdelay '/1']);wire(lms,[xdelay '/1'],product);
    ages=arrayfun(@(a) sprintf('g%d_age%d',k,a),4:6,'UniformOutput',false);
    prev=product;
    for j=1:3
        left=370+90*(j-1);
        delay(lms,ages{j},num2str(1+2*(j==1)),[left row left+60 row+35]);
        wire(lms,prev,[ages{j} '/1']);prev=[ages{j} '/1'];
    end
    sum12=sprintf('somme_g%d_12',k); sum123=sprintf('somme_g%d_123',k);
    addition(lms,sum12,[560 row+60 625 row+95]);
    addition(lms,sum123,[660 row+60 725 row+95]);
    wire(lms,[ages{1} '/1'],[sum12 '/1']);wire(lms,[ages{2} '/1'],[sum12 '/2']);
    wire(lms,[sum12 '/1'],[sum123 '/1']);wire(lms,prev,[sum123 '/2']);
    sumDelay=sprintf('D1_somme_g%d',k);
    delay(lms,sumDelay,'1',[760 row+60 830 row+95]);
    wire(lms,[sum123 '/1'],[sumDelay '/1']);wire(lms,[sumDelay '/1'],update);
end
hub=[name '/Model_Composer_Hub'];
vmchub_set_param(hub,name,'SelectSubsystem',1);
vmchub_set_param(hub,name,'SelectHardware','xc7k160tfbg676-3');
set_param(hub,'TargetDirectory','./netlist_A2');
vmchub_set_param(hub,name,'SelectSubsystem',0);
vmchub_set_param(hub,dut,'SelectSubsystem',1);
vmchub_set_param(hub,dut,'FPGAClockPeriod','25');
vmchub_set_param(hub,dut,'SimulinkSystemPeriod','2.5e-8');
set_param(name,'SimulationCommand','update');
end

function delay(parent,name,latency,position)
add_block('hdlBasic/Delay',[parent '/' name],'latency',latency, ...
    'reg_retiming','off','rst','off','en','off','Position',position);
end

function addition(parent,name,position)
add_block('hdlBasic/AddSub',[parent '/' name],'mode','Addition','precision','Full', ...
    'latency','0','en','off','use_behavioral_HDL','on','Position',position);
end

function wire(parent,source,destination)
add_line(parent,source,destination,'autorouting','on');
end
