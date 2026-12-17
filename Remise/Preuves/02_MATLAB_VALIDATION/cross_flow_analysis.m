function cross_flow_analysis
% Recalculate exact common-data equivalence and visualize the comparable cores.
C=fileparts(fileparts(mfilename('fullpath')));B=fileparts(C);figdir=fullfile(B,'Rapport','Figures');
if ~isfolder(figdir),mkdir(figdir);end
T=readtable(fullfile(C,'01_CSV','cross_flow_comparison.csv'));
S=readtable(fullfile(C,'01_CSV','A1_LMS_signals.csv'));W=readtable(fullfile(C,'01_CSV','A1_LMS_weights.csv'));
files={'cross_flow_HLS_BASE_RTL_results.csv','cross_flow_HLS_PARALLEL_RTL_results.csv','cross_flow_VHDL_results.csv'};
names={'HLS BASE','HLS PARALLELE','VHDL'};checks={};allR=cell(1,3);
for j=1:3
 R=readtable(fullfile(C,'01_CSV',files{j}));assert(height(R)==2000);allR{j}=R;
 dy=R.y_raw-round(S.y_mc*2^28);de=R.e_raw-round(S.e_mc*2^14);dw=zeros(2000,5);
 for k=0:4,dw(:,k+1)=R.(sprintf('w%d_raw',k))-round(W.(sprintf('w%d_mc',k))*2^14);end
 differences=nnz(dy)+nnz(de)+nnz(dw);assert(differences==0);
 checks(end+1,:)={names{j},2000,max(abs(dy)),max(abs(de)),max(abs(dw(:))),differences}; %#ok<AGROW>
end
writetable(cell2table(checks,'VariableNames',{'implementation','samples','Emax_y_integer','Emax_e_integer','Ew_max_integer','nonzero_values'}),fullfile(C,'01_CSV','cross_flow_recomputed.csv'));
ids={'HLS_BASE_COMMON','HLS_PARALLEL_COMMON','VHDL_COMMON','MC_A1'};M=T([],:);
for k=1:4,M=[M;T(strcmp(T.implementation_id,ids{k}),:)];end %#ok<AGROW>
labels={'HLS seq.','HLS par.','VHDL','MC A1'};freq=numeric(M.Fmax_projected_mhz);rate=numeric(M.throughput_projected_mechs);wns=numeric(M.WNS_ns);
f=figure('Visible','off','Color','w','Position',[10 10 1250 850]);
subplot(2,2,1);n=1:80;plot(n-1,S.y_mc(n),'k-','LineWidth',1.2);hold on;
plot(n-1,allR{2}.y_raw(n)/2^28,'ro');plot(n-1,allR{3}.y_raw(n)/2^28,'b.');grid on;
xlabel('Indice logique n');ylabel('Sortie y');legend('MC A1','HLS RTL par.','Netlist VHDL');title('Meme fonction et memes entrees, 80 premiers points');
subplot(2,2,2);for j=1:3,plot(S.n,allR{j}.y_raw-round(S.y_mc*2^28));hold on;end
grid on;xlabel('Indice logique n');ylabel('Ecart entier y / MC');legend(names);title('Zero ecart sur 2000 sorties');
subplot(2,2,3);for k=0:4,plot(S.n,allR{2}.(sprintf('w%d_raw',k))/2^14);hold on;end
grid on;xlabel('Indice logique n');ylabel('Poids HLS aligne');legend('w0','w1','w2','w3','w4');title('Les cinq trajectoires de poids correspondent a MC A1');
subplot(2,2,4);for j=1:3,plot(S.n,allR{j}.e_raw-round(S.e_mc*2^14));hold on;end
grid on;xlabel('Indice logique n');ylabel('Ecart entier e / MC');legend(names);title('Erreur LMS : memes conversions et saturation');
print(f,'-dpng','-r160',fullfile(figdir,'Cross_flow_validation.png'));close(f);
f=figure('Visible','off','Color','w','Position',[10 10 1250 850]);
subplot(2,2,1);bar(freq);set(gca,'XTickLabel',labels);ylabel('Fmax projetee (MHz)');grid on;title('La frequence seule ne determine pas le debit');
subplot(2,2,2);bar(rate);set(gca,'XTickLabel',labels);hold on;yline(20,'r--','Objectif 20 Mech/s');ylabel('Capacite projetee (Mech/s)');grid on;title('Fmax / intervalle : II HLS ou clock enable RTL');
subplot(2,2,3);bar(wns);set(gca,'XTickLabel',labels);hold on;yline(0,'k-');ylabel('WNS (ns)');grid on;title('Meme cible -3, Tclk = 25 ns, entrees au front descendant');
subplot(2,2,4);bar([55 2 2 2]);set(gca,'XTickLabel',labels);ylabel('Intervalle entre entrees (cycles)');grid on;title('55/2 : II HLS ; 2/2 : cadence ce, pas un II HLS');
print(f,'-dpng','-r160',fullfile(figdir,'Cross_flow_performance.png'));close(f);
f=figure('Visible','off','Color','w','Position',[10 10 1250 850]);
subplot(2,2,1);bar(numeric(M.LUT));set(gca,'XTickLabel',labels);ylabel('LUT');grid on;title('Vivado post-synthese : cout logique');
subplot(2,2,2);bar(numeric(M.FF));set(gca,'XTickLabel',labels);ylabel('Slice registers');grid on;title('Registres externes aux DSP, pas tout le stockage');
subplot(2,2,3);bar(numeric(M.DSP));set(gca,'XTickLabel',labels);ylabel('DSP');grid on;title('Partage sequentiel ou produits en parallele');
E=readtable(fullfile(C,'01_CSV','cross_flow_HLS_estimates.csv'));
subplot(2,2,4);bar([E.LUT,numeric(M.LUT(1:2))]);set(gca,'XTickLabel',{'HLS seq.','HLS par.'});legend('Estimation HLS','Synthese Vivado');ylabel('LUT');grid on;title('Deux niveaux de mesure a distinguer');
print(f,'-dpng','-r160',fullfile(figdir,'Cross_flow_resources.png'));close(f);
disp('CROSS_FLOW_ANALYSIS_PASS');
end
function v=numeric(x)
if isnumeric(x),v=x;else,v=str2double(string(x));end
end
