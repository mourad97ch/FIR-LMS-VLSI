function metrics=valider_A2_reference()
% Reproduit la convergence et prepare les valeurs entieres pour xsim.
here=fileparts(mfilename('fullpath')); root=fileparts(fileparts(here));
addpath(fullfile(root,'matlab','A1'));
out=fullfile(root,'synthesis','A2');
dataset=fullfile(root,'data','inputs','common_regenerated','common_inputs.csv');
T=readtable(dataset); cfg=A1_config;
assert(height(T)==cfg.Ns && isequal(T.n,(0:cfg.Ns-1)'));
x=T.x; d=T.d;
provenance=jsondecode(fileread(fullfile(fileparts(dataset),'provenance.json')));
a1=A1_LMS_reference(x,d,cfg); a2=A2_RLA_reference(x,d);
% x=d=0.5 en n=0 donne g0=0.0625 ; les trois phases le
% recoivent en n=5,6,7. Le tap zero seul est alors non nul.
pulse=[0.5;zeros(15,1)]; r=A2_RLA_reference(pulse,pulse);
assert(isequal(find(r.w_after(:,1)~=0),(6:16)'));
assert(all(r.w_after(6:end,1)==0.0625) && nnz(r.w_after(:,2:end))==0);
zero=A2_RLA_reference(zeros(16,1),zeros(16,1));
assert(nnz([zero.y zero.e zero.w_after])==0);
S=2^14;
vectors=@(r) [r.x*S,r.d*S,r.y*S^2,r.e*S,r.w_after*S];
file=fopen(fullfile(out,'vectors_XSIM.txt'),'w'); assert(file>=0);
cleanup=onCleanup(@() fclose(file));
edges=repmat([-2; 2-1/S; 0; 2-1/S; -2; -2; 2-1/S; 0],8,1);
edge=A2_RLA_reference(edges,circshift(edges,1));
fprintf(file,[repmat('%d ',1,8) '%d\n'],[vectors(a2);vectors(r);vectors(edge)]');
clear cleanup
n=(0:cfg.Ns-1)';
signals=table(n,n*cfg.Ts,a2.x,a2.d,a1.y,a1.e,a2.y,a2.e,'VariableNames', ...
    {'n','time_s','x','d','y_A1_MATLAB','e_A1_MATLAB','y_A2_MATLAB','e_A2_MATLAB'});
weights=array2table([n,a2.w_before,a2.w_after],'VariableNames', ...
    ["n","w_used_"+(0:4),"w_new_"+(0:4)]);
writetable(signals,fullfile(out,'A2_signals_reference.csv'));
writetable(weights,fullfile(out,'A2_weights_reference.csv'));
metrics=struct('samples',cfg.Ns,'dataset_sha256',provenance.csv_sha256,'A1',stats(a1), ...
    'A2',stats(a2),'distance_weights_L2',norm(a1.w_after(end,:)-a2.w_after(end,:)), ...
    'A2_saturations_y_e_w',a2.saturations);
fid=fopen(fullfile(out,'A2_convergence.json'),'w'); assert(fid>=0);
fprintf(fid,'%s\n',jsonencode(metrics,'PrettyPrint',true)); fclose(fid);
f=figure('Visible','off','Color','white','Position',[20 20 1200 900]);
tiledlayout(4,1);
nexttile; plot(n,[a2.d a1.y a2.y]); legend('d','A1','A2'); ylabel('Sortie');
nexttile; plot(n,[a1.e a2.e]); legend('A1','A2'); ylabel('Erreur quantifiee');
nexttile; semilogy(n,max(movmean([a1.e.^2 a2.e.^2],[49 0]),eps));
legend('A1','A2'); ylabel('MSE, fenetre causale 50');
nexttile; plot(n,a2.w_after); legend('w0','w1','w2','w3','w4'); ylabel('Poids A2'); xlabel('Echantillon n');
exportgraphics(f,fullfile(out,'A2_convergence.png'),'Resolution',150);
close(f);
disp(metrics);
end

function s=stats(r)
start=mean(r.e(1:200).^2); steady=mean(r.e(1801:2000).^2);
gain=NaN;
if start>0 || steady>0
    gain=10*log10(start/steady);
end
s=struct('MSE_start',start,'MSE_ss',steady,'Ge_dB',gain, ...
    'weights_final',r.w_after(end,:));
end
