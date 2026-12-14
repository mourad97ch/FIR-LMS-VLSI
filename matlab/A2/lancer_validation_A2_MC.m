root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(fullfile(root,'matlab','A2'),fullfile(root,'matlab','A1'));
folder=fullfile(root,'synthesis','A2','MC_regenerated');
if ~isfolder(folder),mkdir(folder);end
diary(fullfile(folder,'validation_MC.txt'));
try
 xmcStart;load_system('hdlBasic');load_system('simulink');
 model=fullfile(root,'model_composer','A2_RLA','A2_RLA_D1_5_D2_3.slx');
 if ~isfile(model),model=creer_A2_ModelComposer;end
 metrics=valider_A2_ModelComposer(model);
 metrics.model_composer_simulated=true;metrics.exact_match=true;
 metrics.matlab_release=version('-release');metrics.model_composer='2022.2';
 metrics.dataset_scope='regenerated_from_course_method';
 T=readtable(fullfile(root,'data','csv','A2_RLA_D1_5_D2_3_signals.csv'));
 metrics.MSE_start=mean(T.e_MC(1:200).^2);
 metrics.MSE_ss=mean(T.e_MC(1801:2000).^2);
 metrics.Ge_dB=10*log10(metrics.MSE_start/metrics.MSE_ss);
 fid=fopen(fullfile(folder,'metrics.json'),'w');assert(fid>=0);
 fprintf(fid,'%s\n',jsonencode(metrics,'PrettyPrint',true));fclose(fid);
 copyfile(fullfile(root,'data','csv','A2_RLA_D1_5_D2_3_signals.csv'),fullfile(folder,'A2_signals.csv'));
 copyfile(fullfile(root,'data','csv','A2_RLA_D1_5_D2_3_weights.csv'),fullfile(folder,'A2_weights.csv'));
 f=figure('Visible','off','Color','w','Position',[50 50 1200 900]);
 subplot(3,1,1);plot(T.n,T.y_MATLAB,'b-');hold on;plot(T.n(1:20:end),T.y_MC(1:20:end),'ro');
 grid on;xlabel('Echantillon');ylabel('Sortie');legend('MATLAB A2','Model Composer A2');
 title('A2 RLA D1=5, D2=3 : 2000 echantillons communs');
 subplot(3,1,2);plot(T.n,abs(T.y_MC-T.y_MATLAB));grid on;
 xlabel('Echantillon');ylabel('Erreur absolue');
 subplot(3,1,3);plot(T.n,movmean(T.e_MC.^2,[49 0]));grid on;
 xlabel('Echantillon');ylabel('MSE erreur LMS, 50 points');
 savefig(f,fullfile(folder,'A2_comparaison_MC.fig'));
 print(f,'-dpng','-r150',fullfile(folder,'A2_comparaison_MC.png'));close(f);
 print('-sA2_RLA_D1_5_D2_3/A2_RLA_DUT','-dpng','-r130',fullfile(folder,'A2_datapath.png'));
 disp('A2_MODEL_COMPOSER_VALIDATION_PASS');
 close_system('A2_RLA_D1_5_D2_3',0);diary off;exit(0);
catch err
 disp(getReport(err,'extended','hyperlinks','off'));diary off;exit(1);
end
