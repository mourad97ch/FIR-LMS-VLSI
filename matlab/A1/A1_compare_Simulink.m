function m=A1_compare_Simulink(name,x,d,cfg,label,out)
% Comparaison exacte, avec cinq poids exportes apres mise a jour.
r=A1_LMS_reference(x,d,cfg);s=A1_FIR_LMS_double_model(x,d,cfg);
assert(isequal(r.y,s.y) && isequal(r.w_after,s.w_after));
n=(0:cfg.Ns-1)';time=n*cfg.Ts;mw=get_param(name,'ModelWorkspace');
assignin(mw,'Ns',cfg.Ns);assignin(mw,'Ts',cfg.Ts);assignin(mw,'mu',cfg.mu);
assignin(mw,'x_input',[time,x]);assignin(mw,'d_input',[time,d]);
simout=sim(name);y=double(simout.y_sim.Data(:));e=double(simout.e_sim.Data(:));
w=squeeze(double(simout.w_sim.Data));if size(w,1)~=cfg.Ns,w=w';end
assert(numel(y)==cfg.Ns && isequal(size(w),[cfg.Ns 5]));
assert(max(abs(simout.y_sim.Time(:)-time))<1e-15);
dy=y-r.y;de=e-r.e;dw=w-r.w_after;
assert(all(dy==0) && all(de==0) && all(dw(:)==0),'A1:Simulink_mismatch','Divergence numerique');
m=struct('dataset',label,'samples',cfg.Ns,'Emax_y',max(abs(dy)), ...
    'MAE_y',mean(abs(dy)),'MSE_y',mean(dy.^2),'Emax_e',max(abs(de)), ...
    'MSE_e',mean(de.^2),'Ewk_max',max(abs(dw),[],1),'Ew_max',max(abs(dw(:))), ...
    'MSE_start',mean(e(1:200).^2),'MSE_ss',mean(e(1801:2000).^2), ...
    'weights_final_matlab',r.w_after(end,:),'weights_final_simulink',w(end,:), ...
    'latency_samples',0,'sample_period_ns',cfg.Ts*1e9, ...
    'matlab_release',version('-release'),'model_composer',false, ...
    'teacher_supplied_dataset',false,'dataset_regenerated',true);
m.Ge_dB=10*log10(m.MSE_start/m.MSE_ss);
T=table(n,time,x,d,r.y,y,r.e,e,dy,de,abs(dy),abs(de), ...
    'VariableNames',{'n','time_s','input','reference','y_matlab','y_simulink', ...
    'e_matlab','e_simulink','delta_y','delta_e','abs_delta_y','abs_delta_e'});
writetable(T,fullfile(out,'A1_LMS_signals_Simulink.csv'));
C=table(n,time);
for k=0:4
    C.(sprintf('w%d_matlab',k))=r.w_after(:,k+1);
    C.(sprintf('w%d_simulink',k))=w(:,k+1);
end
writetable(C,fullfile(out,'A1_LMS_weights_Simulink.csv'));
fig=figure('Visible','off','Position',[100 100 1100 800]);
subplot(2,2,1);plot(n(1:80),d(1:80),n(1:80),r.y(1:80),'--',n(1:80),y(1:80),':');
legend('d','MATLAB','Simulink');xlabel('80 premiers echantillons');ylabel('Amplitude');grid on;
subplot(2,2,2);plot(n,r.e,n,e,'--');legend('e MATLAB','e Simulink');xlabel('Echantillon');ylabel('Erreur LMS');grid on;
subplot(2,2,3);plot(n,movmean(e.^2,[49 0]));xlabel('Echantillon');ylabel('Moyenne e^2 sur 50 points');grid on;
subplot(2,2,4);plot(n,w);legend('w0','w1','w2','w3','w4');xlabel('Echantillon');ylabel('Poids apres mise a jour');grid on;
sgtitle('A1 - Jeu commun regenere depuis la methode du cours');
exportgraphics(fig,fullfile(out,'A1_validation_jeu_commun.png'));close(fig);
fid=fopen(fullfile(out,'metrics.json'),'w');fprintf(fid,'%s\n',jsonencode(m,'PrettyPrint',true));fclose(fid);
disp(m);
end
