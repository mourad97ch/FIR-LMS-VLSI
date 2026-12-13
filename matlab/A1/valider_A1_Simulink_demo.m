function metrics = valider_A1_Simulink_demo
% Validation complete sur jeu DEMO genere, et prefixe reel de 300 points.
% Aucun jeu genere ici n'est presente comme donnees officielles du projet.
here=fileparts(mfilename('fullpath'));addpath(here);root=fileparts(fileparts(here));
out=fullfile(root,'synthesis','A1','demo_simulink');if ~isfolder(out),mkdir(out);end
cfg=A1_config;rng(1064,'twister');
d=0.5*sign(randn(cfg.Ns,1));h=[.5976;.02873;-.1360;.02210;.00964];
x=filter(h,1,d)+.01*randn(cfg.Ns,1);
modelFile=creer_A1_Simulink;[~,name]=fileparts(modelFile);mw=get_param(name,'ModelWorkspace');
metrics=compare_case('DEMO_GENERE_2000',x,d,cfg,name,mw,out);
xKnown=readmatrix(fullfile(root,'data','inputs','yn_Lab_A2_source.txt'));
dKnown=readmatrix(fullfile(root,'data','inputs','inp_Lab_A2_source.txt'));
partial=cfg;partial.Ns=numel(dKnown);partial.Ntrain=partial.Ns;
metrics.partial=compare_case('PREFIXE_DISPONIBLE_300',xKnown(1:partial.Ns),dKnown,partial,name,mw,out);
% Validation du modele lui-meme sur des cas diriges, avec etat reinitialise
% a chaque lancement de simulation ; pas seulement tests de la reference.
small=cfg;small.Ns=32;small.Ntrain=32;
metrics.directed_zero=compare_case('TEST_ZERO_32',zeros(32,1),ones(32,1),small,name,mw,out);
xb=repmat([-2;2-2^-14;0;2^-14],8,1);
metrics.directed_bounds=compare_case('TEST_BORNES_32',xb,flipud(xb),small,name,mw,out);
xi=zeros(32,1);xi(1)=1;di=zeros(32,1);di(1)=1;
metrics.directed_impulse=compare_case('TEST_IMPULSION_32',xi,di,small,name,mw,out);
% Le fichier enregistre est rouvert sur le cas de demonstration de 2000 points.
assignin(mw,'Ns',cfg.Ns);assignin(mw,'Ts',cfg.Ts);
assignin(mw,'x_input',[(0:cfg.Ns-1)'*cfg.Ts,x]);
assignin(mw,'d_input',[(0:cfg.Ns-1)'*cfg.Ts,d]);
save_system(name,modelFile);
print(['-s' name],'-dpng','-r120',fullfile(out,'A1_Simulink_datapath.png'));
print(['-s' name '/LMS_tap_0'],'-dpng','-r150',fullfile(out,'A1_cellule_adaptation.png'));
fid=fopen(fullfile(out,'metrics.json'),'w');fprintf(fid,'%s\n',jsonencode(metrics,'PrettyPrint',true));fclose(fid);
save(fullfile(out,'demo_inputs.mat'),'x','d','cfg');
close_system(name,0);disp(metrics);
end
function m=compare_case(label,x,d,cfg,name,mw,out)
r=A1_FIR_LMS_reference(x,d,cfg);s=A1_FIR_LMS_double_model(x,d,cfg);
assert(isequal(r.y,s.y) && isequal(r.w_after,s.w_after));
n=(0:cfg.Ns-1)';time=n*cfg.Ts;
assignin(mw,'Ns',cfg.Ns);assignin(mw,'Ts',cfg.Ts);assignin(mw,'mu',cfg.mu);
assignin(mw,'x_input',[time,x]);assignin(mw,'d_input',[time,d]);
simout=sim(name);ys=double(simout.y_sim.Data(:));es=double(simout.e_sim.Data(:));
ws=squeeze(double(simout.w_sim.Data));if size(ws,1)~=cfg.Ns,ws=ws';end
assert(numel(ys)==cfg.Ns && size(ws,1)==cfg.Ns && size(ws,2)==5);
dy=ys-r.y;de=es-r.e;dw=ws-r.w_after;
assert(max(abs(dy))==0 && max(abs(de))==0 && max(abs(dw(:)))==0,'A1:simulink','Divergence Simulink');
m=struct('dataset',label,'samples',cfg.Ns,'Emax_y',max(abs(dy)), ...
    'MAE_y',mean(abs(dy)),'MSE_y',mean(dy.^2),'Emax_e',max(abs(de)), ...
    'MSE_e',mean(de.^2),'Ew_max',max(abs(dw(:))),'different_outputs',nnz(dy), ...
    'matlab_release',version('-release'),'model_composer',false, ...
    'official_dataset',false,'synthesis_done',false,'timing_validated',false, ...
    'latency_samples',0,'sample_period_ns',50,'base_clock_modelled',false);
if cfg.Ns>=2000
    m.MSE_start=mean(r.e(1:200).^2);m.MSE_ss=mean(r.e(1801:2000).^2);
    m.Ge_dB=10*log10(m.MSE_start/m.MSE_ss);
end
m.weights_final=r.w_after(end,:);
T=table(n,time,x,d,r.y,ys,r.e,es,abs(dy),abs(de), ...
    'VariableNames',{'n','time_s','input','reference','y_matlab','y_simulink', ...
    'e_matlab','e_simulink','abs_delta_y','abs_delta_e'});
writetable(T,fullfile(out,[label '_signals.csv']));
C=table(n,time);for k=0:4
    C.(sprintf('w%d_matlab',k))=r.w_after(:,k+1);
    C.(sprintf('w%d_simulink',k))=ws(:,k+1);
end
writetable(C,fullfile(out,[label '_weights.csv']));
f=figure('Visible','off','Position',[100 100 1100 800]);
shown=1:min(80,cfg.Ns);
subplot(2,2,1);plot(n(shown),d(shown),n(shown),r.y(shown),'--',n(shown),ys(shown),':');
grid on;legend('d','MATLAB','Simulink');ylabel('Amplitude');xlabel('80 premiers echantillons');
subplot(2,2,2);plot(n,r.e,n,es,'--');grid on;legend('e MATLAB','e Simulink');ylabel('Erreur');
subplot(2,2,3);plot(n,movmean(r.e.^2,[49 0]));grid on;ylabel('Moyenne e^2, fenetre 50');xlabel('Echantillon');
subplot(2,2,4);plot(n,r.w_after);grid on;ylabel('Poids apres mise a jour');xlabel('Echantillon');
legend('w0','w1','w2','w3','w4','Location','best');
sgtitle(strrep(label,'_',' '));exportgraphics(f,fullfile(out,[label '_validation.png']));close(f);
fprintf('%s : %d sorties, Emax y/e/w = %.17g / %.17g / %.17g\n',label,cfg.Ns,m.Emax_y,m.Emax_e,m.Ew_max);
end
