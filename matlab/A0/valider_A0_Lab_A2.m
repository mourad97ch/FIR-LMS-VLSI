function metrics = valider_A0_Lab_A2
% Validation sur les fichiers Lab A2 confirmes par Mourad.
% Aucun tirage aleatoire : les donnees existantes sont figees.
project=fileparts(fileparts(fileparts(mfilename('fullpath'))));
inputs=fullfile(project,'data','inputs');
csvdir=fullfile(project,'data','csv');
figdir=fullfile(project,'figures','A0');
modeldir=fullfile(project,'model_composer','A0_FIR');
addpath(fileparts(mfilename('fullpath')));
assert(strcmp(version('-release'),'2021b'),'MATLAB R2021b attendu');
x_raw=readmatrix(fullfile(inputs,'yn_Lab_A2_source.txt'));
d_partial=readmatrix(fullfile(inputs,'inp_Lab_A2_source.txt'));
x_raw=x_raw(:); d_partial=d_partial(:);
Ns=2000; Ts=50e-9; Tbase=25e-9;
assert(numel(x_raw)==Ns && all(isfinite(x_raw)),'Entrees invalides');
h=[0.5976;0.02873;-0.1360;0.02210;0.00964];
% Pas de demi-LSB dans les sources decimales de cet essai : round est
% equivalent au mode Round du Gateway pour ces valeurs particulieres.
assert(all(abs(abs(x_raw*2^14-round(x_raw*2^14))-0.5)>1e-9));
x=min(max(round(x_raw*2^14),-32768),32767)/2^14;
w=min(max(round(h*2^14),-32768),32767)/2^14;
y_matlab=A0_FIR_reference(x,w);
assert(max(abs(y_matlab-filter(w,1,x)))==0,'References MATLAB divergentes');
y_high_precision=A0_FIR_reference(x_raw,h);
d_ref=nan(Ns,1); d_ref(1:numel(d_partial))=d_partial;
n=(0:Ns-1)'; time_s=n*Ts;
load_system(fullfile(modeldir,'A0_FIR.slx'));
name='A0_FIR'; mw=get_param(name,'ModelWorkspace');
assignin(mw,'Ts',Ts); assignin(mw,'Tbase',Tbase);
assignin(mw,'Ns',Ns); assignin(mw,'w',w);
assignin(mw,'x_project',[time_s,x_raw]);
source=[name '/Entree_test_local'];
if getSimulinkBlockHandle(source)~=-1
    set_param(source,'Name','Entree_Lab_A2');
end
set_param([name '/Entree_Lab_A2'],'VariableName','x_project');
d=[name '/FIR_5_taps'];
for k=0:4
    set_param(sprintf('%s/w%d_fixe',d,k),'const',num2str(w(k+1),17));
end
hub=[name '/Model_Composer_Hub'];
vmchub_set_param(hub,d,'FPGAClockPeriod','25');
vmchub_set_param(hub,d,'SimulinkSystemPeriod','2.5e-8');
assert(strcmp(get_param(hub,'ProjDevicePart'),'xc7k160tfbg676-3'));
out=sim(name);
y_mc=double(out.y_mc.Data(:)); time_mc=out.y_mc.Time(:);
assert(numel(y_mc)==Ns,'Nombre de sorties incorrect');
assert(all(isfinite(y_mc)),'Sorties non finies');
assert(max(abs(time_mc-time_s))<1e-15,'Indices temporels non alignes');
delta_y=y_matlab-y_mc; abs_delta_y=abs(delta_y);
metrics=struct('samples',Ns,'Emax',max(abs_delta_y), ...
    'MAE',mean(abs_delta_y),'MSE',mean(delta_y.^2), ...
    'different_samples',nnz(delta_y),'latency_base_cycles',0, ...
    'input_saturations',nnz(x_raw < -2 | x_raw > 2-2^-14), ...
    'reference_samples_available',numel(d_partial), ...
    'max_quantization_effect',max(abs(y_high_precision-y_matlab)));
% La latence nulle a ete mesuree sur impulsion lors du test de construction.
% Cet essai verifie aussi l'alignement explicite des 2000 horodatages.
assert(metrics.Emax==0,'A0 ne reproduit pas la reference quantifiee');
T=table(n,time_s,x_raw,x,d_ref,y_matlab,y_mc,delta_y,abs_delta_y, ...
    y_high_precision,'VariableNames',{'n','time_s','x_raw','x', ...
    'd_ref','y_matlab','y_mc','delta_y','abs_delta_y','y_high_precision'});
writetable(T,fullfile(csvdir,'A0_FIR_signals.csv'));
C=table(n);
for k=0:4
    C.(sprintf('w%d_matlab',k))=repmat(w(k+1),Ns,1);
    C.(sprintf('w%d_mc',k))=repmat(str2double(get_param(sprintf('%s/w%d_fixe',d,k),'const')),Ns,1);
end
writetable(C,fullfile(csvdir,'A0_FIR_coefficients.csv'));
% Paquet commun pour Haroun : x complet, coefficients A0 et d partiel marque.
save(fullfile(inputs,'donnees_communes_Lab_A2.mat'),'x_raw','x','d_ref', ...
    'h','w','Ts','Tbase','Ns');
fid=fopen(fullfile(modeldir,'validation_A0_Lab_A2.json'),'w');
assert(fid~=-1); fprintf(fid,'%s',jsonencode(metrics)); fclose(fid);
status=evalin(mw,'A0_status');
status.official_dataset=true;
status.dataset_source='Lab A2/yn.txt : 2000 valeurs, confirmation Mourad';
status.validation_passed=true; status.validation_Emax=metrics.Emax;
status.validation_MAE=metrics.MAE; status.validation_MSE=metrics.MSE;
status.desired_reference_complete=false;
assignin(mw,'A0_status',status);
notes=find_system(name,'FindAll','on','Type','annotation');
for a=notes(:)'
    txt=get_param(a,'Name');
    if contains(txt,'A0 - FIR Model Composer')
        set_param(a,'Name',sprintf(['A0 - FIR Model Composer 2022.2\n' ...
        'Cible : xc7k160tfbg676-3 ; Tclk,target = 25 ns ; Ts = 50 ns.\n' ...
        'Entree : 2000 valeurs yn du Lab A2, confirmees par Mourad.\n' ...
        'Cinq produits et quatre sommes combinatoires : aucun pipeline ajoute.']));
    end
end
save_system(name);
print(['-s' name],'-dpng','-r130',fullfile(modeldir,'A0_FIR_vue_ensemble.png'));
f=figure('Visible','off','Color','w','Position',[100 100 1250 760]);
subplot(2,1,1); plot(n,y_matlab,'b-','LineWidth',1); hold on;
plot(n(1:15:end),y_mc(1:15:end),'ro','MarkerSize',3);
grid on; xlabel('Indice n'); ylabel('Amplitude');
title('A0 FIR : MATLAB et Model Composer - 2000 echantillons');
legend('MATLAB quantifie','Model Composer (marqueurs espaces)','Location','best');
subplot(2,1,2); plot(n(1:80),y_matlab(1:80),'b-','LineWidth',1.2); hold on;
plot(n(1:80),y_mc(1:80),'ro','MarkerSize',4); grid on;
xlabel('Indice n'); ylabel('Amplitude'); title('Detail des 80 premiers echantillons');
legend('MATLAB quantifie','Model Composer','Location','best');
savefig(f,fullfile(figdir,'A0_comparaison_MATLAB_MC.fig'));
print(f,'-dpng','-r140',fullfile(figdir,'A0_comparaison_MATLAB_MC.png'));
close(f);
f=figure('Visible','off','Color','w','Position',[100 100 1250 550]);
plot(n,abs_delta_y,'b-','LineWidth',1.4); hold on;
plot([0 Ns-1],[2^-28 2^-28],'--','Color',[0.5 0.5 0.5]);
grid on; xlabel('Indice n'); ylabel('|y MATLAB - y MC|');
ylim([0 1.2*2^-28]); xlim([0 Ns-1]);
title(sprintf('A0 : Emax = %.3g ; MAE = %.3g ; MSE = %.3g',metrics.Emax,metrics.MAE,metrics.MSE));
legend('Erreur mesuree','1 LSB de la sortie Fix36,28','Location','best');
savefig(f,fullfile(figdir,'A0_erreur_absolue.fig'));
print(f,'-dpng','-r140',fullfile(figdir,'A0_erreur_absolue.png')); close(f);
disp(metrics);
disp('A0_LAB_A2_VALIDATION_OK');
close_system(name,0);
end
