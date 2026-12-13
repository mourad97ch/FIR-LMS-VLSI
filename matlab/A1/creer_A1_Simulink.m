function modelFile = creer_A1_Simulink
% Modele NUMERIQUE Simulink R2025a, pas un modele Vitis Model Composer.
% Produits/sommes doubles exacts pour les operandes binaires de cette politique.
% Les conversions Fix16,14 sont decomposees en scale/round/saturation/descale.
here=fileparts(mfilename('fullpath'));root=fileparts(fileparts(here));
folder=fullfile(root,'model_composer','A1_LMS');if ~isfolder(folder),mkdir(folder);end
name='A1_LMS_Simulink_R2025a';
if bdIsLoaded(name),close_system(name,0);end
new_system(name);load_system('simulink');
set_param(name,'SolverType','Fixed-step','Solver','FixedStepDiscrete', ...
    'FixedStep','Ts','StopTime','(Ns-1)*Ts','ReturnWorkspaceOutputs','on', ...
    'SaveOutput','off','SaveTime','off');
mw=get_param(name,'ModelWorkspace');cfg=A1_config;
assignin(mw,'Ts',cfg.Ts);assignin(mw,'Ns',cfg.Ns);assignin(mw,'mu',cfg.mu);
assignin(mw,'x_input',[(0:cfg.Ns-1)'*cfg.Ts,zeros(cfg.Ns,1)]);
assignin(mw,'d_input',[(0:cfg.Ns-1)'*cfg.Ts,zeros(cfg.Ns,1)]);
for item={'x','d'}
    key=item{1};yy=100+120*strcmp(key,'d');
    add_block('simulink/Sources/From Workspace',[name '/' key '_source'], ...
        'VariableName',[key '_input'],'Interpolate','off', ...
        'OutputAfterFinalValue','Holding final value','Position',[25 yy 150 yy+30]);
    addq([name '/Q_' key],[190 yy-10 275 yy+40]);
    add_line(name,[key '_source/1'],['Q_' key '/1']);
end
add_block('simulink/Ports & Subsystems/Subsystem',[name '/FIR'], ...
    'Position',[365 55 650 160]);d=[name '/FIR'];empty_subsystem(d);
add_block('simulink/Ports & Subsystems/In1',[d '/x'],'Position',[20 35 50 55]);
signals={'x/1'};
for k=1:4
    block=sprintf('z_x_%d',k);xx=70+150*k;
    add_block('simulink/Discrete/Unit Delay',[d '/' block], ...
        'SampleTime','Ts','InitialCondition','0','Position',[xx 30 xx+60 70]);
    add_line(d,signals{k},[block '/1']);signals{k+1}=[block '/1'];
end
for k=0:4
    xx=100+180*k;
    add_block('simulink/Ports & Subsystems/In1',[d sprintf('/w%d',k)], ...
        'Port',num2str(k+2),'Position',[xx 130 xx+30 150]);
    add_block('simulink/Math Operations/Product',[d sprintf('/p%d',k)], ...
        'Inputs','**','Position',[xx 220 xx+55 265]);
    add_line(d,signals{k+1},sprintf('p%d/1',k),'autorouting','on');
    add_line(d,sprintf('w%d/1',k),sprintf('p%d/2',k),'autorouting','on');
end
previous='p0/1';
for k=1:4
    block=sprintf('a%d',k);xx=250+180*k;
    add_block('simulink/Math Operations/Sum',[d '/' block], ...
        'Inputs','++','Position',[xx 330 xx+45 370]);
    add_line(d,previous,[block '/1'],'autorouting','on');
    add_line(d,sprintf('p%d/1',k),[block '/2'],'autorouting','on');previous=[block '/1'];
end
add_block('simulink/Ports & Subsystems/Out1',[d '/y'],'Position',[1100 340 1130 360]);
add_line(d,previous,'y/1');
add_block('simulink/Ports & Subsystems/Out1',[d '/taps'],'Port','2', ...
    'Position',[1100 470 1130 490]);
add_block('simulink/Signal Routing/Mux',[d '/taps_vector'],'Inputs','5', ...
    'Position',[1030 430 1040 530]);
for k=1:5,add_line(d,signals{k},sprintf('taps_vector/%d',k),'autorouting','on');end
add_line(d,'taps_vector/1','taps/1');
add_line(name,'Q_x/1','FIR/1','autorouting','on');
addq([name '/Q_y'],[730 50 815 100]);add_line(name,'FIR/1','Q_y/1');
add_block('simulink/Math Operations/Sum',[name '/Erreur'], ...
    'Inputs','+-','Position',[885 185 930 225]);
add_line(name,'Q_d/1','Erreur/1','autorouting','on');
add_line(name,'Q_y/1','Erreur/2','autorouting','on');
addq([name '/Q_e'],[980 180 1065 230]);add_line(name,'Erreur/1','Q_e/1');
add_block('simulink/Math Operations/Gain',[name '/mu_e'], ...
    'Gain','mu','Position',[1120 185 1190 225]);add_line(name,'Q_e/1','mu_e/1');
add_block('simulink/Signal Routing/Demux',[name '/taps_split'],'Outputs','5', ...
    'Position',[700 330 710 580]);add_line(name,'FIR/2','taps_split/1','autorouting','on');
for k=0:4
    yy=340+130*k;prefix=sprintf('LMS_tap_%d',k);
    add_block('simulink/Ports & Subsystems/Subsystem',[name '/' prefix], ...
        'Position',[840 yy 1090 yy+85]);s=[name '/' prefix];empty_subsystem(s);
    add_block('simulink/Ports & Subsystems/In1',[s '/x'],'Port','1','Position',[25 30 55 50]);
    add_block('simulink/Ports & Subsystems/In1',[s '/mu_e'],'Port','2','Position',[25 100 55 120]);
    add_block('simulink/Math Operations/Product',[s '/correction'],'Inputs','**', ...
        'Position',[115 60 165 105]);
    add_block('simulink/Math Operations/Sum',[s '/mise_a_jour'],'Inputs','++', ...
        'Position',[235 60 275 105]);
    addq([s '/Q_w'],[330 55 410 110]);
    add_block('simulink/Discrete/Unit Delay',[s '/etat_coefficient'], ...
        'SampleTime','Ts','InitialCondition','0','Position',[460 55 530 110]);
    add_block('simulink/Ports & Subsystems/Out1',[s '/w_ancien'],'Port','1', ...
        'Position',[600 65 630 85]);
    add_block('simulink/Ports & Subsystems/Out1',[s '/w_nouveau'],'Port','2', ...
        'Position',[600 170 630 190]);
    add_line(s,'x/1','correction/1');add_line(s,'mu_e/1','correction/2');
    add_line(s,'correction/1','mise_a_jour/1');
    add_line(s,'etat_coefficient/1','mise_a_jour/2','autorouting','on');
    add_line(s,'mise_a_jour/1','Q_w/1');add_line(s,'Q_w/1','etat_coefficient/1');
    add_line(s,'etat_coefficient/1','w_ancien/1');add_line(s,'Q_w/1','w_nouveau/1','autorouting','on');
    add_line(name,sprintf('taps_split/%d',k+1),[prefix '/1'],'autorouting','on');
    add_line(name,'mu_e/1',[prefix '/2'],'autorouting','on');
    add_line(name,[prefix '/1'],sprintf('FIR/%d',k+2),'autorouting','on');
end
add_block('simulink/Signal Routing/Mux',[name '/poids_apres_mise_a_jour'], ...
    'Inputs','5','Position',[1200 390 1210 930]);
for k=0:4,add_line(name,sprintf('LMS_tap_%d/2',k),sprintf('poids_apres_mise_a_jour/%d',k+1),'autorouting','on');end
for item={'y','e','w'}
    key=item{1};yy=80+80*find(strcmp(key,{'y','e','w'}));
    add_block('simulink/Sinks/To Workspace',[name '/Export_' key], ...
        'VariableName',[key '_sim'],'SaveFormat','Timeseries', ...
        'SampleTime','Ts','Position',[1320 yy 1450 yy+30]);
end
add_line(name,'FIR/1','Export_y/1','autorouting','on');
add_line(name,'Q_e/1','Export_e/1','autorouting','on');
add_line(name,'poids_apres_mise_a_jour/1','Export_w/1','autorouting','on');
add_block('built-in/Note',[name '/' sprintf(['CANDIDAT NUMERIQUE SIMULINK R2025a\n' ...
    'Ce modele ne contient pas les blocs Vitis Model Composer.\n' ...
    '5 taps ; mu=0.25 ; coefficients initiaux nuls ; adaptation continue.\n' ...
    'Aucun resultat de synthese ou de timing FPGA revendique.'])], ...
    'Position',[30 950 700 1080]);
modelFile=fullfile(folder,[name '.slx']);save_system(name,modelFile);
end
function empty_subsystem(p)
delete_line(p,'In1/1','Out1/1');delete_block([p '/In1']);delete_block([p '/Out1']);
end
function addq(path,pos)
add_block('simulink/Ports & Subsystems/Subsystem',path,'Position',pos);empty_subsystem(path);
add_block('simulink/Ports & Subsystems/In1',[path '/u'],'Position',[25 45 55 65]);
add_block('simulink/Math Operations/Gain',[path '/Echelle'],'Gain','16384','Position',[95 35 160 75]);
add_block('simulink/Math Operations/Rounding Function',[path '/Arrondi'], ...
    'Operator','round','Position',[205 35 270 75]);
add_block('simulink/Discontinuities/Saturation',[path '/Saturation'], ...
    'UpperLimit','32767','LowerLimit','-32768','Position',[315 35 385 75]);
add_block('simulink/Math Operations/Gain',[path '/Valeur'],'Gain','1/16384','Position',[430 35 500 75]);
add_block('simulink/Ports & Subsystems/Out1',[path '/q'],'Position',[550 45 580 65]);
add_line(path,'u/1','Echelle/1');add_line(path,'Echelle/1','Arrondi/1');
add_line(path,'Arrondi/1','Saturation/1');add_line(path,'Saturation/1','Valeur/1');add_line(path,'Valeur/1','q/1');
end
