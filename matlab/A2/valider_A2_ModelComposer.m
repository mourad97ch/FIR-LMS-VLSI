function metrics=valider_A2_ModelComposer(modelFile)
% Compare the native A2 model at the actual sample times and export evidence.
here=fileparts(mfilename('fullpath')); root=fileparts(fileparts(here));
if nargin==0
    modelFile=fullfile(root,'model_composer','A2_RLA','A2_RLA_D1_5_D2_3.slx');
end
assert(isfile(modelFile),'Generate the native Model Composer model first.');
T=readtable(fullfile(root,'data','inputs','common_regenerated','common_inputs.csv'));
r=A2_RLA_reference(T.x,T.d);
[~,name]=fileparts(modelFile); load_system(modelFile);
s=sim(name,'ReturnWorkspaceOutputs','on');
n=T.n; t=n*50e-9;
ym=trace(s.get('y_mc'),t); em=trace(s.get('e_mc'),t);
wm=zeros(numel(n),5);
for k=0:4,wm(:,k+1)=trace(s.get(sprintf('w%d_mc',k)),t);end
dy=ym-r.y; de=em-r.e; dw=wm-r.w_after;
metrics=struct('samples',numel(n),'Emax_y',max(abs(dy)), ...
    'MAE_y',mean(abs(dy)),'MSE_y',mean(dy.^2),'Emax_e',max(abs(de)), ...
    'MSE_e',mean(de.^2),'Ewk_max',max(abs(dw),[],1),'Ew_max',max(abs(dw(:))));
folder=fullfile(root,'data','csv');
if ~isfolder(folder),mkdir(folder);end
signals=table(n,t,r.x,r.d,r.y,ym,r.e,em,'VariableNames', ...
    {'n','time_s','x','d','y_MATLAB','y_MC','e_MATLAB','e_MC'});
weights=array2table([n,r.w_after,wm],'VariableNames', ...
    ["n","w"+(0:4)+"_MATLAB","w"+(0:4)+"_MC"]);
writetable(signals,fullfile(folder,[name '_signals.csv']));
writetable(weights,fullfile(folder,[name '_weights.csv']));
disp(metrics);
assert(~any([dy;de;dw(:)]),'MATLAB and Model Composer differ.');
end

function values=trace(ts,t)
assert(numel(ts.Time)==numel(t) && all(abs(ts.Time(:)-t)<1e-12), ...
    'Unexpected sample times; investigate latency and valid cycles.');
values=double(ts.Data(:));
assert(numel(values)==numel(t) && all(isfinite(values)));
end
