function A1_export_MC_figures
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
folder=fullfile(root,'synthesis','A1','MC_regenerated');
s=readtable(fullfile(folder,'A1_LMS_signals.csv'));w=readtable(fullfile(folder,'A1_LMS_weights.csv'));
f=figure('Visible','off','Position',[50 50 1100 720]);
subplot(2,2,1);plot(s.n(1:80),[s.reference(1:80),s.y_matlab(1:80)]);hold on;
plot(s.n(1:80),s.y_mc(1:80),'k--');legend('d','MATLAB','MC');ylabel('Sortie');grid on;
subplot(2,2,2);plot(s.n,s.e_matlab);hold on;plot(s.n,s.e_mc,'k--');legend('MATLAB','MC');ylabel('Erreur LMS');grid on;
subplot(2,2,3);plot(s.n,movmean(s.e_matlab.^2,[49 0]));hold on;
plot(s.n,movmean(s.e_mc.^2,[49 0]),'k--');legend('MATLAB','MC');ylabel('Moyenne e^2 (50 points)');grid on;
subplot(2,2,4);hold on;cc=lines(5);labels={};
for k=0:4
 plot(w.n,w.(sprintf('w%d_matlab',k)),'Color',cc(k+1,:));
 plot(w.n,w.(sprintf('w%d_mc',k)),'--','Color',cc(k+1,:));
 labels(end+1:end+2)={sprintf('w%d MATLAB',k),sprintf('w%d MC',k)};
end
legend(labels,'Location','eastoutside');ylabel('Poids apres mise a jour');grid on;
for k=1:4,subplot(2,2,k);xlabel('Echantillon');end
sgtitle('A1 : MATLAB et Model Composer superposes (ecarts exacts nuls)');
exportgraphics(f,fullfile(folder,'A1_MC_validation.png'),'Resolution',160);close(f);
end
