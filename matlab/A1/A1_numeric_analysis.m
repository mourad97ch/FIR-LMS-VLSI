function summary=A1_numeric_analysis(dataset,scope)
% Dynamique et effet de quantification du candidat A1, sur un jeu identifie.
if nargin<2,scope='demo';end
[x,d,cfg,source]=A1_load_dataset(dataset,scope);
r=A1_LMS_reference(x,d,cfg);xq=A1_quantize(x);dq=A1_quantize(d);
w=zeros(5,1);hist=zeros(5,1);yhp=zeros(2000,1);ehp=yhp;
whp=zeros(2000,5);nodes=zeros(2000,28);first=zeros(6,29);
for n=1:2000
    hist=[xq(n);hist(1:4)];
    yhp(n)=w'*hist;ehp(n)=dq(n)-yhp(n);w=w+cfg.mu*ehp(n)*hist;whp(n,:)=w';
    old=r.w_before(n,:)';products=old.*hist;acc=cumsum(products);
    mu_e=cfg.mu*r.e(n);correction=mu_e*hist;update=old+correction;
    nodes(n,:)=[xq(n),dq(n),r.y(n),r.e(n),mu_e,products',acc',correction',update',max(abs(old)),max(abs(update)),max(abs(hist))];
    if n<=6
        first(n,:)=[n-1,hist',old',r.y(n),r.e(n),mu_e,correction',r.w_after(n,:),products'];
    end
end
labels={'x','d','y','e','mu_e','p0','p1','p2','p3','p4', ...
    'sum0','sum1','sum2','sum3','sum4','dw0','dw1','dw2','dw3','dw4', ...
    'update0','update1','update2','update3','update4','max_w_old','max_update','max_hist'};
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
if strcmp(scope,'regenerated')
    out=fullfile(root,'synthesis','A1','common_regenerated');prefix='COMMON_';
else
    out=fullfile(root,'synthesis','A1','demo_simulink');prefix='DEMO_';
end
ranges=table(labels',min(nodes,[],1)',max(nodes,[],1)',max(abs(nodes),[],1)', ...
    'VariableNames',{'node','minimum','maximum','maximum_absolute'});
writetable(ranges,fullfile(out,[prefix 'signal_ranges.csv']));
names={'n','x0','x1','x2','x3','x4','w0_old','w1_old','w2_old','w3_old','w4_old', ...
    'y','e','mu_e','dw0','dw1','dw2','dw3','dw4','w0_new','w1_new','w2_new','w3_new','w4_new', ...
    'p0','p1','p2','p3','p4'};
writetable(array2table(first,'VariableNames',names),fullfile(out,[prefix 'first_steps.csv']));
delta=r.y-yhp;den=sum(delta.^2);num=sum(yhp.^2);
summary=struct('scope',scope,'source',source, ...
    'comparison','Reference haute precision sur memes x/d deja quantifies', ...
    'Emax_quantization_y',max(abs(delta)),'MSE_quantization_y',mean(delta.^2), ...
    'SNRq_dB',10*log10(num/den),'Ew_quantization_max',max(abs(r.w_after(:)-whp(:))), ...
    'input_saturations',r.input_saturations, ...
    'y_conversion_saturations',r.y_conversion_saturations, ...
    'error_saturations',r.error_saturations,'coefficient_saturations',r.coefficient_saturations, ...
    'MSE_start_high_precision',mean(ehp(1:200).^2), ...
    'MSE_ss_high_precision',mean(ehp(1801:2000).^2));
T=table((0:1999)',yhp,r.y,delta,ehp,r.e,'VariableNames', ...
    {'n','y_high_precision','y_fixed_reference','delta_quantization','e_high_precision','e_fixed_reference'});
writetable(T,fullfile(out,[prefix 'high_precision_comparison.csv']));
fid=fopen(fullfile(out,'numeric_analysis.json'),'w');fprintf(fid,'%s\n',jsonencode(summary,'PrettyPrint',true));fclose(fid);
disp(summary);
end
