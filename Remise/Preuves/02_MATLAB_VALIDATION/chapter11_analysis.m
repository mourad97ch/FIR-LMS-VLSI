function chapter11_analysis
% No Git operation. Reads frozen data; writes Chapter 11 derived CSV only.
here=fileparts(mfilename('fullpath'));C=fileparts(here);B=fileparts(C);
csvdir=fullfile(C,'01_CSV');figdir=fullfile(B,'Rapport','Figures');
if ~isfolder(figdir),mkdir(figdir);end
if ~isfolder(fullfile(B,'Etude_precision')),mkdir(fullfile(B,'Etude_precision'));end
T=chapter11_inputs;
if height(T)~=2000,error('Expected the fixed 2000-sample common data');end
x=T.x;d=T.d;n=(0:1999)';hp=chapter11_reference(x,d,chapter11_cases('HIGH_PRECISION'));
legacy=chapter11_reference(x,d,chapter11_cases('A3_LEGACY'));
S=readtable(fullfile(C,'01_CSV','A3_RLA_Retimed_signals.csv'));
legacyError=max(abs([legacy.y-S.y_A3_MC;legacy.e-S.e_A3_MC]));
fprintf('Archived decimal CSV legacy discrepancy: %.17g\n',legacyError);
assert(legacyError<1e-14,'Legacy oracle mismatch (beyond decimal serialization tolerance)');
WK=readtable(fullfile(C,'01_CSV','A3_RLA_Retimed_weights.csv'));
for k=0:4,assert(max(abs(legacy.w(:,k+1)-WK.(sprintf('w%d_A3_MC',k))))<1e-14);end
writetable(array2table([n,hp.z],'VariableNames',[{'n'},hp.names]),fullfile(csvdir,'chapter11_high_precision.csv'));
Z=hp.z;N=size(Z,1);mu=mean(Z);K=cov(Z);sd=std(Z,0,1);lo=min(Z);hi=max(Z);mx=max(abs(Z));
signal=string(hp.names(:));mean_=mu';variance=diag(K);std_=sd';min_=lo';max_=hi';max_abs=mx';
stats=table(signal,mean_,variance,std_,min_,max_,max_abs,'VariableNames', ...
 {'signal','mean','variance','std','min','max','max_abs'});
writetable(stats,fullfile(csvdir,'chapter11_statistics.csv'));
cr={};for i=1:35,for j=1:35
 cor=NaN;if sd(i)>0 && sd(j)>0,cor=K(i,j)/(sd(i)*sd(j));end
 cr(end+1,:)={hp.names{i},hp.names{j},K(i,j),cor}; %#ok<AGROW>
end,end
writetable(cell2table(cr,'VariableNames',{'row_signal','column_signal','covariance','correlation'}),fullfile(csvdir,'chapter11_covariance.csv'));
decision={};delta=4;
for i=1:35
 A=max(mx(i),delta*sd(i));I=1;while A>=2^(I-1)-2^-15,I=I+1;end
 % Minimum statistical allocation and actual P0 full-precision implementation.
 F=14;Fe=15;L=16;
 totals=[L,L,2*L+4,L,L+16,repmat(2*L,1,5),2*L+(0:4), ...
 repmat(2*L+18,1,5),repmat(L,1,5),repmat(2*L+16,1,5),repmat(2*L+19,1,5)];
 fractions=[F,F,2*F,Fe,Fe+14,repmat(2*F,1,5),repmat(2*F,1,5), ...
 repmat(F+Fe+14,1,5),repmat(F,1,5),repmat(F+Fe+14,1,5),repmat(F+Fe+14,1,5)];
 decision(end+1,:)={hp.names{i},K(i,i),sd(i),mx(i),delta,A,totals(i)-fractions(i),totals(i),fractions(i),I, ...
 'P0 actual format; statistical minimum kept separately; common tap interfaces and natural arithmetic guard bits retained'}; %#ok<AGROW>
end
writetable(cell2table(decision,'VariableNames',{'signal_group','variance','std','max_abs','delta','design_amplitude','integer_bits','total_bits','fractional_bits','minimum_integer_bits','rationale'}),fullfile(csvdir,'chapter11_wordlength_decision.csv'));
names={'P0_ROUND_SAT','P1_ROUND_SAT','P1_TRUNC_SAT','P2_ROUND_SAT', ...
 'P0_ROUND_WRAP','P1_ROUND_WRAP','P1_TRUNC_WRAP','P2_ROUND_WRAP'};
metrics=[];ranges={};formats={};events={};stress={};results=cell(1,8);
stressHP=chapter11_reference(8*x,8*d,chapter11_cases('HIGH_PRECISION'));
for a=1:numel(names)
 c=chapter11_cases(names{a});r=chapter11_reference(x,d,c);results{a}=r;
 dy=r.y-hp.y;de=r.e-hp.e;dw=r.w-hp.w;
 m=struct('configuration',names{a},'bits',c.L,'rounding',c.rounding,'overflow_policy',c.overflow, ...
 'samples',N,'MSE_y',mean(dy.^2),'SNRq_dB',10*log10(sum(hp.y.^2)/sum(dy.^2)), ...
 'MAE_y',mean(abs(dy)),'Emax_y',max(abs(dy)),'MSE_e',mean(de.^2), ...
 'Ew_max',max(abs(dw(:))),'Ew_final',max(abs(dw(end,:))), ...
 'MSE_start',mean(r.e(1:200).^2),'MSE_ss',mean(r.e(1801:2000).^2), ...
 'Ge_dB',10*log10(mean(r.e(1:200).^2)/mean(r.e(1801:2000).^2)), ...
 'N_overflow',r.N_overflow,'finite',all(isfinite(r.z(:))), ...
 'bounded_weights',max(abs(r.w(:)))<2,'latency_samples',1);
 if a==1,metrics=m;else,metrics(a)=m;end
 data=table(n,hp.y,r.y,hp.e,r.e,'VariableNames',{'n','y_HP','y_fixed','e_HP','e_fixed'});
 for k=0:4,data.(sprintf('w%d_HP',k))=hp.w(:,k+1);data.(sprintf('w%d_fixed',k))=r.w(:,k+1);end
 writetable(data,fullfile(csvdir,['Chapter11_' names{a} '_signals.csv']));
 for i=1:35,ranges(end+1,:)={names{a},hp.names{i},min(r.z(:,i)),max(r.z(:,i)),max(abs(r.z(:,i)))};end %#ok<AGROW>
 qnames={'x','d','Q_y','Q_e','Q_w0','Q_w1','Q_w2','Q_w3','Q_w4'};
 for i=1:9,events(end+1,:)={names{a},qnames{i},r.overflow_counts(i),N};end %#ok<AGROW>
 % Guard bits are derived from the existing full-precision operator chain.
 F=c.L-2;Fe=c.L-c.Ie;
 groups={'x','d','Q_y','Q_e','weights','FIR_products','FIR_accumulation', ...
 'mu_constant','mu_e','gradient_products','gradient_sum_3','weight_accumulator'};
 Ls=[c.L c.L c.L c.L c.L 2*c.L 2*c.L+4 16 c.L+16 2*c.L+16 2*c.L+18 2*c.L+19];
 Fs=[F F F Fe F 2*F 2*F 14 Fe+14 F+Fe+14 F+Fe+14 F+Fe+14];
 for i=1:numel(groups)
  rnd=c.rounding;ov=c.overflow;if i>=6,rnd='EXACT_FULL';ov='NATURAL_GROWTH';end
  formats(end+1,:)={names{a},groups{i},Ls(i),Fs(i),Ls(i)-Fs(i),true,rnd,ov}; %#ok<AGROW>
 end
 st=chapter11_reference(8*x,8*d,c);stressReferenceFinite=all(isfinite(stressHP.z(:)));
 hpStressMaxW=max(abs(stressHP.w(:)));stressReferenceBounded=stressReferenceFinite && hpStressMaxW<=10;
 stressMSE=NaN;
 if stressReferenceBounded
  candidateMSE=mean((st.y-stressHP.y).^2);if isfinite(candidateMSE),stressMSE=candidateMSE;end
 end
 stress(end+1,:)={names{a},8,st.N_overflow,max(abs(st.w(:))),mean(st.e(end-199:end).^2),stressMSE,stressReferenceFinite,stressReferenceBounded,hpStressMaxW, ...
 'Auxiliary amplitude stress only; HP bounded flag means all finite and max_abs_weight<=10; MSE unavailable if divergent'}; %#ok<AGROW>
 fprintf('%s SNRq=%.6f MSEss=%.12g overflow=%d stress=%d\n',names{a},m.SNRq_dB,m.MSE_ss,m.N_overflow,st.N_overflow);
end
writetable(struct2table(metrics),fullfile(csvdir,'chapter11_precision.csv'));
writetable(cell2table(ranges,'VariableNames',{'configuration','signal_group','min','max','max_abs'}),fullfile(csvdir,'chapter11_signal_ranges.csv'));
writetable(cell2table(formats,'VariableNames',{'configuration','signal_group','total_bits','fractional_bits','integer_bits','signed','rounding_mode','overflow_mode'}),fullfile(csvdir,'chapter11_signal_formats.csv'));
writetable(cell2table(events,'VariableNames',{'configuration','conversion','N_overflow','samples'}),fullfile(csvdir,'chapter11_overflow_by_node.csv'));
writetable(cell2table(stress,'VariableNames',{'configuration','amplitude_factor','N_overflow','max_abs_weight','MSE_ss','MSE_y_vs_stress_HP','HP_reference_finite','HP_reference_bounded','HP_max_abs_weight','scope'}),fullfile(csvdir,'chapter11_overflow_stress.csv'));
save(fullfile(B,'Etude_precision','chapter11_results.mat'),'hp','results','metrics','stats','K','names');
f=figure('Visible','off','Color','w','Position',[10 10 1300 850]);
subplot(2,2,1);bar([metrics(1:4).SNRq_dB]);set(gca,'XTickLabel',{'P0','P1 ROUND','P1 TRUNC','P2'});ylabel('SNRq (dB)');grid on;title('Quantification de sortie / reference haute precision');
subplot(2,2,2);semilogy(n,movmean(hp.e.^2,[49 0]),'k','LineWidth',1.2);hold on;
for i=1:4,semilogy(n,movmean(results{i}.e.^2,[49 0]));end
grid on;xlabel('Indice logique n');ylabel('MSE glissante 50 points');legend('HP','P0','P1 ROUND','P1 TRUNC','P2');title('Adaptation LMS : memes fenetres de comparaison');
subplot(2,2,3);for i=1:4,plot(n,results{i}.y-hp.y);hold on;end
grid on;xlabel('Indice logique n');ylabel('y fixe - y HP');legend('P0','P1 ROUND','P1 TRUNC','P2');title('Erreur de quantification et dynamique adaptative');
subplot(2,2,4);bar([metrics(1:4).Ew_final]);set(gca,'XTickLabel',{'P0','P1 ROUND','P1 TRUNC','P2'});grid on;ylabel('max_k |w fixe - w HP| a n=1999');title('Erreur finale sur les cinq poids');
print(f,'-dpng','-r160',fullfile(figdir,'Chapter11_precision.png'));close(f);
f=figure('Visible','off','Color','w','Position',[10 10 1200 540]);
subplot(1,2,1);imagesc(corrcoef(Z));axis square;colorbar;caxis([-1 1]);title('Correlation normalisee des 35 noeuds HP');xlabel('Noeud (ordre CSV)');ylabel('Noeud (ordre CSV)');
subplot(1,2,2);bar([mx' (4*sd)']);grid on;xlim([0 36]);xlabel('Noeud (ordre CSV)');ylabel('Amplitude');legend('Pic observe','4 ecarts-types');title('Enveloppes pour choisir les bits entiers');
print(f,'-dpng','-r160',fullfile(figdir,'Chapter11_statistiques.png'));close(f);
fprintf('CHAPTER11_NUMERIC_ANALYSIS_PASS\n');
end


