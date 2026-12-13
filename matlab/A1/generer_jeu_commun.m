function dataset=generer_jeu_commun(seed)
% Regeneration complete x/d selon la methode du script fourni FIR_LMS_EQ_2.m.
% Ce jeu n'est pas un fichier distribue par l'enseignant. A employer a
% l'identique pour A0-A3 ; ne pas le melanger avec l'ancien yn.txt.
if nargin<1,seed=1064;end
validateattributes(seed,{'numeric'},{'scalar','integer','nonnegative'});
here=fileparts(mfilename('fullpath'));root=fileparts(fileparts(here));
folder=fullfile(root,'data','inputs','common_regenerated');
if ~isfolder(folder),mkdir(folder);end
cfg=A1_config;h=[.5976;.02873;-.1360;.02210;.00964];SNR_parameter=10;
rng(seed,'twister');rng_initial=rng;
d=.5*sign(2*randn(cfg.Ns,1)+1);
noise_standard=randn(cfg.Ns,1);
clean=zeros(cfg.Ns,1);history=zeros(5,1);
for n=1:cfg.Ns
    history=[d(n);history(1:4)];clean(n)=history'*h;
end
% Formule conservee telle qu'ecrite dans le script fourni. Ce parametre
% nomme SNR ne signifie PAS que le signal obtenu possede un SNR de 10 dB.
noise_scale=10^(-SNR_parameter);
noise=noise_scale*noise_standard;x=clean+noise;
assert(all(isfinite(x)) && all(isfinite(d)) && numel(d)==2000);
T=table((0:cfg.Ns-1)',(0:cfg.Ns-1)'*cfg.Ts,x,d,clean,noise, ...
    'VariableNames',{'n','time_s','x','d','channel_output','noise'});
csvfile=fullfile(folder,'common_inputs.csv');writetable(T,csvfile);
source=struct('status','REGENERATED_FROM_COURSE_METHOD','seed',seed, ...
    'generator','twister','samples',cfg.Ns,'method_source','FIR_LMS_EQ_2.m, Lab A2, Messaoud Ahmed Ouameur', ...
    'desired_formula','0.5*sign(2*randn(Ns,1)+1)', ...
    'channel',h','noise_formula','randn(Ns,1)*10^(-10)', ...
    'source_parameter_named_SNR',SNR_parameter,'noise_standard_deviation',noise_scale, ...
    'measured_snr_db',10*log10(sum(clean.^2)/sum(noise.^2)), ...
    'mu',cfg.mu,'adaptation_samples',cfg.Ntrain, ...
    'changes_from_old_lab','Graine fixee ; export d complet ; adaptation A1 continue au lieu du gel ancien', ...
    'teacher_supplied_file',false,'same_data_required_A0_A3',true, ...
    'csv_sha256',A1_sha256(csvfile));
dataset=fullfile(folder,'common_inputs.mat');
save(dataset,'x','d','cfg','h','noise','clean','source','rng_initial');
fid=fopen(fullfile(folder,'provenance.json'),'w');fprintf(fid,'%s\n',jsonencode(source,'PrettyPrint',true));fclose(fid);
fprintf('JEU_COMMUN_REGENERE: %d x, %d d, graine=%d, SHA256 CSV=%s\n',numel(x),numel(d),seed,source.csv_sha256);
end
