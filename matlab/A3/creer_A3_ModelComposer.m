function model=creer_A3_ModelComposer
% Retiming du cut-set FIR / erreur, a arithmetique A2 inchangee.
assert(strcmp(version('-release'),'2021b'));
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
name='A3_RLA_Retimed';folder=fullfile(root,'model_composer','A3_Retiming');
if ~isfolder(folder),mkdir(folder);end
model=fullfile(folder,[name '.slx']);
assert(~isfile(model),'A3 existe deja : ne pas ecraser un modele');
copyfile(fullfile(root,'model_composer','A2_RLA','A2_RLA_D1_5_D2_3.slx'),model);
load_system(model);
set_param([name '/A2_RLA_DUT'],'Name','A3_RLA_DUT');
dut=[name '/A3_RLA_DUT'];fir=[dut '/FIR'];
% Les cinq produits restent combinatoires. Registres explicites pleine precision.
for k=0:4
 if k==0,destination='somme1/1';else,destination=sprintf('somme%d/2',k);end
 source=sprintf('p%d/1',k);reg=sprintf('RT_produit%d',k);
 delete_line(fir,source,destination);
 delay(fir,reg,[430 30+80*k 500 70+80*k]);
 add_line(fir,source,[reg '/1'],'autorouting','on');
 add_line(fir,[reg '/1'],destination,'autorouting','on');
end
delete_line(dut,'GW_d/1','soustraction_d_y/1');
delay(dut,'RT_reference_d',[420 240 510 280]);
add_line(dut,'GW_d/1','RT_reference_d/1','autorouting','on');
add_line(dut,'RT_reference_d/1','soustraction_d_y/1','autorouting','on');
delete_line(dut,'Q_e/1','D1_erreur_age1/1');
delete_line(dut,'D1_erreur_age1/1','mu_e/2');
delete_block([dut '/D1_erreur_age1']);
add_line(dut,'Q_e/1','mu_e/2','autorouting','on');
% Alignement des sorties d'observation des poids seulement : pas de feedback.
for k=0:4
 src=sprintf('Mise_a_jour_LMS/%d',k+6);dst=sprintf('GW_out_w%d/1',k);
 reg=sprintf('RT_observation_w%d',k);
 delete_line(dut,src,dst);delay(dut,reg,[1320 300+80*k 1410 340+80*k]);
 add_line(dut,src,[reg '/1'],'autorouting','on');
 add_line(dut,[reg '/1'],dst,'autorouting','on');
end
% 2000 donnees + un point de vidage ; temps reconstruits depuis les indices.
T=readtable(fullfile(root,'data','inputs','common_regenerated','common_inputs.csv'));
assert(height(T)==2000 && all(isfinite(T.x)) && all(isfinite(T.d)));
mw=get_param(name,'ModelWorkspace');
assignin(mw,'Ns',2001);assignin(mw,'x_project',[(0:2000)'*50e-9,[T.x;0]]);
assignin(mw,'d_project',[(0:2000)'*50e-9,[T.d;0]]);
assignin(mw,'A3_latency_samples',1);assignin(mw,'A3_latency_base_cycles',2);
hub=[name '/Model_Composer_Hub'];
vmchub_set_param(hub,name,'SelectSubsystem',1);
vmchub_set_param(hub,name,'SelectHardware','xc7k160tfbg676-3');
set_param(hub,'TargetDirectory','./netlist_A3');
vmchub_set_param(hub,name,'SelectSubsystem',0);
vmchub_set_param(hub,dut,'SelectSubsystem',1);
vmchub_set_param(hub,dut,'FPGAClockPeriod','25');
vmchub_set_param(hub,dut,'SimulinkSystemPeriod','2.5e-8');
save_system(name,model);
end
function delay(p,n,pos)
add_block('hdlBasic/Delay',[p '/' n],'latency','1','reg_retiming','off', ...
 'rst','off','en','off','Position',pos);
end
