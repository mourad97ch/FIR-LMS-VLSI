function metrics=valider_A3_ModelComposer
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(fullfile(root,'matlab','A2'));
T=readtable(fullfile(root,'data','inputs','common_regenerated','common_inputs.csv'));
r=A2_RLA_reference(T.x,T.d);N=2000;t=(0:N-1)'*50e-9;
% Rejouer la base A2, pour une comparaison MC A2 / MC A3 en pleine precision.
load_system(fullfile(root,'model_composer','A2_RLA','A2_RLA_D1_5_D2_3.slx'));
a2=sim('A2_RLA_D1_5_D2_3');
y2=values(a2.y_mc,t);e2=values(a2.e_mc,t);w2=zeros(N,5);
for k=0:4,w2(:,k+1)=values(a2.(sprintf('w%d_mc',k)),t);end
assert(isequal(y2,r.y) && isequal(e2,r.e) && isequal(w2,r.w_after));
close_system('A2_RLA_D1_5_D2_3',0);
name='A3_RLA_Retimed';model=fullfile(root,'model_composer','A3_Retiming',[name '.slx']);
if ~isfile(model),creer_A3_ModelComposer;else,load_system(model);end
a3=sim(name);time_all=(0:N)'*50e-9;
yall=values(a3.y_mc,time_all);eall=values(a3.e_mc,time_all);wall=zeros(N+1,5);
for k=0:4,wall(:,k+1)=values(a3.(sprintf('w%d_mc',k)),time_all);end
assert(yall(1)==0 && eall(1)==0 && all(wall(1,:)==0),'Etat initial incorrect');
% Decalage fixe derive du graphe, sans recherche de correlation.
y3=yall(2:end);e3=eall(2:end);w3=wall(2:end,:);
dy=y3-r.y;de=e3-r.e;dw=w3-r.w_after;
d23=y3-y2;de23=e3-e2;dw23=w3-w2;
metrics=struct('samples',N,'raw_samples',N+1,'latency_samples',1, ...
 'latency_base_cycles',2,'Emax_y',max(abs(dy)),'MAE_y',mean(abs(dy)), ...
 'MSE_y',mean(dy.^2),'Emax_e',max(abs(de)),'MSE_e',mean(de.^2), ...
 'Ewk_max',max(abs(dw),[],1),'Ew_max',max(abs(dw(:))), ...
 'Emax_y_A2_A3',max(abs(d23)),'MSE_y_A2_A3',mean(d23.^2), ...
 'Emax_e_A2_A3',max(abs(de23)),'Ew_max_A2_A3',max(abs(dw23(:))), ...
 'A2_resimulated',true,'model_composer_simulated',true, ...
 'exact_match',all([dy;de;dw(:);d23;de23;dw23(:)]==0), ...
 'MSE_start',mean(e3(1:200).^2),'MSE_ss',mean(e3(1801:2000).^2));
metrics.Ge_dB=10*log10(metrics.MSE_start/metrics.MSE_ss);
out=fullfile(root,'synthesis','A3','MC_regenerated');if ~isfolder(out),mkdir(out);end
n=T.n;time_s=t;time_A3_s=t+50e-9;
S=table(n,time_s,time_A3_s,r.x,r.d,r.y,y2,y3,r.e,e2,e3,dy,d23, ...
 'VariableNames',{'n','time_s','time_A3_s','x','d','y_MATLAB','y_A2_MC','y_A3_MC', ...
 'e_MATLAB','e_A2_MC','e_A3_MC','delta_y_MATLAB_A3','delta_y_A2_A3'});
writetable(S,fullfile(out,'A3_RLA_Retimed_signals.csv'));
C=table(n,time_s,time_A3_s);
for k=0:4
 C.(sprintf('w%d_MATLAB',k))=r.w_after(:,k+1);
 C.(sprintf('w%d_A2_MC',k))=w2(:,k+1);
 C.(sprintf('w%d_A3_MC',k))=w3(:,k+1);
end
writetable(C,fullfile(out,'A3_RLA_Retimed_weights.csv'));
R=array2table([time_all,yall,eall,wall],'VariableNames', ...
 {'time_s','y_raw','e_raw','w0_raw','w1_raw','w2_raw','w3_raw','w4_raw'});
writetable(R,fullfile(out,'A3_raw_with_fill.csv'));
fid=fopen(fullfile(out,'metrics.json'),'w');fprintf(fid,'%s\n',jsonencode(metrics,'PrettyPrint',true));fclose(fid);
disp(metrics);assert(metrics.exact_match,'A3:equivalence','Retiming non equivalent');
f=figure('Visible','off','Color','w','Position',[50 50 1200 900]);
subplot(3,1,1);plot(n(1:100),y2(1:100),'b-');hold on;plot(n(1:100),y3(1:100),'ro');
grid on;legend('A2 MC','A3 MC aligne');xlabel('Echantillon logique');ylabel('Sortie');
title('A2 / A3 : retiming, retard A3 de 1 echantillon (2 cycles de base)');
subplot(3,1,2);plot(n,abs(d23));grid on;xlabel('Echantillon');ylabel('|A2 - A3|');
subplot(3,1,3);plot(n,w3);grid on;xlabel('Echantillon');ylabel('Poids A3 alignes');legend('w0','w1','w2','w3','w4');
savefig(f,fullfile(out,'A3_equivalence.fig'));print(f,'-dpng','-r150',fullfile(out,'A3_equivalence.png'));close(f);
print('-sA3_RLA_Retimed/A3_RLA_DUT','-dpng','-r130',fullfile(out,'A3_datapath.png'));
print('-sA3_RLA_Retimed/A3_RLA_DUT/FIR','-dpng','-r130',fullfile(out,'A3_cutset_FIR.png'));
close_system(name,0);disp('A3_MODEL_COMPOSER_EQUIVALENCE_PASS');
end
function v=values(ts,t)
v=double(ts.Data(:));assert(numel(v)==numel(t) && all(isfinite(v)));
assert(max(abs(ts.Time(:)-t))<1e-15,'Horodatages invalides');
end
