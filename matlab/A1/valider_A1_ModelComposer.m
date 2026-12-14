function metrics=valider_A1_ModelComposer(dataset,scope,rebuild)
% Les CSV MC ne sont crees qu'apres simulation reelle et comparaison exacte.
if nargin<2,scope='demo';end
if nargin<3,rebuild=true;end
[x,d,cfg,source]=A1_load_dataset(dataset,scope);
if rebuild
    model=creer_A1_ModelComposer(dataset,scope);
else
    root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
    model=fullfile(root,'model_composer','A1_LMS','A1_LMS.slx');
    load_system(model);
end
[~,name]=fileparts(model);
r=A1_LMS_reference(x,d,cfg);simout=sim(name);
time=(0:cfg.Ns-1)'*cfg.Ts;
y=values(simout.y_mc,time);e=values(simout.e_mc,time);w=zeros(cfg.Ns,5);
for k=0:4,w(:,k+1)=values(simout.(sprintf('w%d_mc',k)),time);end
dy=r.y-y;de=r.e-e;dw=r.w_after-w;
metrics=struct('scope',scope,'source',source,'samples',cfg.Ns, ...
    'Emax_y',max(abs(dy)),'MAE_y',mean(abs(dy)),'MSE_y',mean(dy.^2), ...
    'Emax_e',max(abs(de)),'MSE_e',mean(de.^2), ...
    'Ewk_max',max(abs(dw),[],1),'Ew_max',max(abs(dw(:))), ...
    'weights_final_matlab',r.w_after(end,:),'weights_final_mc',w(end,:), ...
    'MSE_start',mean(e(1:200).^2),'MSE_ss',mean(e(1801:2000).^2), ...
    'model_composer_simulated',true,'synthesis_done',false,'timing_validated',false);
metrics.Ge_dB=10*log10(metrics.MSE_start/metrics.MSE_ss);
metrics.exact_match=all(dy==0) && all(de==0) && all(dw(:)==0);
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
folder=fullfile(root,'synthesis','A1',['MC_' scope]);if ~isfolder(folder),mkdir(folder);end
n=(0:cfg.Ns-1)';
T=table(n,time,x,d,r.y,y,r.e,e,dy,de,abs(dy),abs(de), ...
    'VariableNames',{'n','time_s','input','reference','y_matlab','y_mc', ...
    'e_matlab','e_mc','delta_y','delta_e','abs_delta_y','abs_delta_e'});
writetable(T,fullfile(folder,'A1_LMS_signals.csv'));
C=table(n,time);
for k=0:4
    C.(sprintf('w%d_matlab',k))=r.w_after(:,k+1);
    C.(sprintf('w%d_mc',k))=w(:,k+1);
end
writetable(C,fullfile(folder,'A1_LMS_weights.csv'));
fid=fopen(fullfile(folder,'metrics.json'),'w');fprintf(fid,'%s\n',jsonencode(metrics,'PrettyPrint',true));fclose(fid);
assert(metrics.exact_match,'A1:MC_mismatch','Ecart MC : voir les fichiers de diagnostic, sans PASS');
f=figure('Visible','off','Position',[50 50 1000 650]);
subplot(2,2,1);plot(0:79,d(1:80),'Color',[.6 .6 .6]);hold on;
plot(0:79,y(1:80));grid on;xlabel('Echantillon');ylabel('Amplitude');legend('d','Model Composer');
subplot(2,2,2);plot(0:cfg.Ns-1,e);grid on;xlabel('Echantillon');ylabel('Erreur LMS (MC)');
subplot(2,2,3);plot(0:cfg.Ns-1,movmean(e.^2,[49 0]));grid on;
xlabel('Echantillon');ylabel('Moyenne e^2 sur 50 points');
subplot(2,2,4);plot(0:cfg.Ns-1,w);grid on;xlabel('Echantillon');ylabel('Poids apres mise a jour');
legend('w0','w1','w2','w3','w4');
sgtitle('A1 - Model Composer 2022.2 - Jeu commun regenere');
exportgraphics(f,fullfile(folder,'A1_MC_validation.png'),'Resolution',160);close(f);
if strcmp(scope,'regenerated'),A1_export_MC_figures;end
fprintf('A1_MC_MATCH: scope=%s, %d points. Consulter hardware_metrics.json pour synthese/timing.\n',scope,cfg.Ns);
end
function v=values(ts,time)
v=double(ts.Data(:));
assert(numel(v)==2000 && all(isfinite(v)),'A1:MC_output','Sortie MC invalide');
assert(numel(ts.Time)==numel(time) && max(abs(ts.Time(:)-time))<1e-15, ...
    'A1:MC_alignment','Horodatages non alignes ; mesurer la latence avant comparaison');
end
