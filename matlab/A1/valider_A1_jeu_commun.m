function metrics=valider_A1_jeu_commun
% Point d'entree du jeu complet regenere, distinct du jeu DEMO anterieur.
here=fileparts(mfilename('fullpath'));addpath(here);root=fileparts(fileparts(here));
dataset=generer_jeu_commun(1064);
s=load(dataset,'x','d','cfg');cfg=s.cfg;
% Verification du tirage : meme graine et meme methode => meme CSV.
prov=jsondecode(fileread(fullfile(fileparts(dataset),'provenance.json')));
generer_jeu_commun(1064);
assert(strcmp(prov.csv_sha256,A1_sha256(fullfile(fileparts(dataset),'common_inputs.csv'))));
out=fullfile(root,'synthesis','A1','common_regenerated');if ~isfolder(out),mkdir(out);end
model=creer_A1_Simulink;[~,name]=fileparts(model);
metrics=A1_compare_Simulink(name,s.x,s.d,cfg,'COMMON_REGENERATED_SEED_1064',out);
save_system(name,model);close_system(name,0);
% A0 MATLAB est regenere aussi : les anciens CSV A0 ne sont pas reutilises.
addpath(fullfile(root,'matlab','A0'));w=A1_quantize([.5976;.02873;-.1360;.02210;.00964]);
y0=A0_FIR_reference(A1_quantize(s.x),w);
T=table((0:1999)',s.x,s.d,y0,'VariableNames',{'n','input','reference','A0_y_matlab'});
writetable(T,fullfile(out,'A0_on_common_inputs_MATLAB_only.csv'));
preparer=fullfile(root,'synthesis','A1');addpath(preparer);
preparer_vecteurs_RTL(dataset);
A1_numeric_analysis(dataset,'regenerated');
tests_A1;
end
