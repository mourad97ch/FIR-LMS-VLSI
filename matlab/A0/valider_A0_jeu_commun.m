function metrics = valider_A0_jeu_commun
% Revalidation du modele A0 inchange sur le jeu regenere de Haroun.
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(fileparts(mfilename('fullpath')));
assert(strcmp(version('-release'),'2021b'),'MATLAB R2021b requis');
input=fullfile(root,'data','inputs','common_regenerated','common_inputs.csv');
T=readtable(input); Ns=2000; Ts=50e-9;
assert(height(T)==Ns && all(isfinite(T.x)) && all(isfinite(T.d)));
assert(isequal(T.n,(0:Ns-1)') && max(abs(T.time_s-T.n*Ts))<1e-15);
x_raw=T.x; d_ref=T.d;
assert(all(abs(abs(x_raw*2^14-round(x_raw*2^14))-0.5)>1e-9));
x=min(max(round(x_raw*2^14),-32768),32767)/2^14;
h=[.5976;.02873;-.1360;.02210;.00964];
w=round(h*2^14)/2^14;
y_matlab=A0_FIR_reference(x,w);
assert(isequal(y_matlab,filter(w,1,x)));
model=fullfile(root,'model_composer','A0_FIR','A0_FIR.slx');
load_system(model); name='A0_FIR';
cleanup=onCleanup(@()close_system(name,0));
mw=get_param(name,'ModelWorkspace');
assignin(mw,'Ts',Ts); assignin(mw,'Tbase',25e-9);
assignin(mw,'Ns',Ns); assignin(mw,'w',w);
% Reconstruire les temps depuis les indices : les decimales du CSV peuvent
% depasser de quelques ulp un instant d'echantillonnage Simulink.
time_s=T.n*Ts;
assignin(mw,'x_project',[time_s x_raw]);
assert(strcmp(get_param([name '/Entree_Lab_A2'],'VariableName'),'x_project'));
for k=0:4
 block=sprintf('%s/FIR_5_taps/w%d_fixe',name,k);
 assert(str2double(get_param(block,'const'))==w(k+1));
end
out=sim(name); y_mc=double(out.y_mc.Data(:));
assert(numel(y_mc)==Ns && all(isfinite(y_mc)));
assert(max(abs(out.y_mc.Time(:)-T.time_s))<1e-15);
delta_y=y_matlab-y_mc; abs_delta_y=abs(delta_y);
metrics=struct('architecture','A0_FIR','dataset_scope','regenerated_from_course_method', ...
 'samples',Ns,'reference_samples_available',Ns,'Emax',max(abs_delta_y), ...
 'MAE',mean(abs_delta_y),'MSE',mean(delta_y.^2),'different_samples',nnz(delta_y), ...
 'input_saturations',nnz(x_raw<-2 | x_raw>2-2^-14), ...
 'model_composer_simulated',true,'matlab_release',version('-release'), ...
 'sample_period_ns',50,'clock_target_ns',25,'model_saved_or_modified',false, ...
 'exact_match',all(delta_y==0));
folder=fullfile(root,'synthesis','A0','common_regenerated');
if ~isfolder(folder),mkdir(folder);end
n=T.n;
y_high_precision=A0_FIR_reference(x_raw,h);
signals=table(n,time_s,x_raw,x,d_ref,y_matlab,y_mc,delta_y,abs_delta_y,y_high_precision);
writetable(signals,fullfile(folder,'A0_FIR_signals.csv'));
C=table(n,time_s);
for k=0:4
 C.(sprintf('w%d_matlab',k))=repmat(w(k+1),Ns,1);
 C.(sprintf('w%d_mc',k))=repmat(w(k+1),Ns,1);
end
writetable(C,fullfile(folder,'A0_FIR_coefficients.csv'));
fid=fopen(fullfile(folder,'metrics.json'),'w'); assert(fid~=-1);
fprintf(fid,'%s\n',jsonencode(metrics,'PrettyPrint',true)); fclose(fid);
assert(metrics.exact_match,'Ecart MATLAB/Model Composer');
f=figure('Visible','off','Color','w','Position',[100 100 1200 760]);
subplot(2,1,1);plot(n,y_matlab,'b-');hold on;plot(n(1:20:end),y_mc(1:20:end),'ro');
grid on;xlabel('Echantillon n');ylabel('Amplitude');
title('A0 : MATLAB / Model Composer - nouveau jeu commun (2000 points)');
legend('MATLAB quantifie','Model Composer');
subplot(2,1,2);plot(n(1:80),y_matlab(1:80),'b-');hold on;plot(n(1:80),y_mc(1:80),'ro');
grid on;xlabel('Echantillon n');ylabel('Amplitude');title('Detail des 80 premiers points');
savefig(f,fullfile(folder,'A0_comparaison_MATLAB_MC.fig'));
print(f,'-dpng','-r150',fullfile(folder,'A0_comparaison_MATLAB_MC.png'));close(f);
f=figure('Visible','off','Color','w');plot(n,abs_delta_y);grid on;
xlabel('Echantillon n');ylabel('|y MATLAB - y MC|');ylim([0 2^-28]);
title(sprintf('A0 : Emax = %g ; MSE = %g',metrics.Emax,metrics.MSE));
savefig(f,fullfile(folder,'A0_erreur_absolue.fig'));
print(f,'-dpng','-r150',fullfile(folder,'A0_erreur_absolue.png'));close(f);
disp(metrics);disp('A0_COMMON_MODEL_COMPOSER_PASS');
end
