function [metrics,gains] = compute_project_metrics(proofRoot)
% Recalcul documentaire depuis les CSV canoniques A0-A3, sans simulation.
% La source des metadonnees timing/frequence est timing_comparison.csv.
% Les tables brutes et les metriques maitre ne sont jamais ecrasees.
if nargin<1 || isempty(proofRoot)
    proofRoot=fileparts(fileparts(mfilename('fullpath')));
end
folder=fullfile(proofRoot,'01_CSV');
names={'A0_FIR','A1_LMS','A2_RLA_D1_5_D2_3','A3_RLA_Retimed'};
labels={'A0','A1','A2','A3'};
rows=struct([]);
for a=1:4
    T=readtable(fullfile(folder,[names{a} '_signals.csv']));
    assert(height(T)==2000,'Il faut 2000 indices utiles par architecture.');
    assert(isequal(T.n,(0:1999)'),'Les indices doivent etre 0..1999.');
    switch a
        case 1
            ym=T.y_matlab; yc=T.y_mc; em=[]; ec=[];
        case 2
            ym=T.y_matlab; yc=T.y_mc; em=T.e_matlab; ec=T.e_mc;
        case 3
            ym=T.y_MATLAB; yc=T.y_MC; em=T.e_MATLAB; ec=T.e_MC;
        case 4
            ym=T.y_MATLAB; yc=T.y_A3_MC; em=T.e_MATLAB; ec=T.e_A3_MC;
            assert(all(abs(T.time_A3_s-T.time_s-50e-9)<1e-15), ...
                'Le retard A3 doit etre exactement un echantillon.');
    end
    assert(all(isfinite([ym;yc;em;ec])),'Valeur non finie dans les CSV.');
    dy=ym-yc;
    r=struct('architecture',labels{a},'samples',height(T), ...
        'Emax_y',max(abs(dy)),'MAE_y',mean(abs(dy)), ...
        'MSE_y',mean(dy.^2),'Emax_e',NaN,'MSE_e',NaN, ...
        'Ew_max',NaN,'MSE_start',NaN,'MSE_ss',NaN,'Ge_dB',NaN, ...
        'Emax_y_A2_A3',NaN,'MSE_y_A2_A3',NaN,'Ew_max_A2_A3',NaN);
    if a>1
        de=em-ec;r.Emax_e=max(abs(de));r.MSE_e=mean(de.^2);
        r.MSE_start=mean(ec(1:200).^2);r.MSE_ss=mean(ec(1801:2000).^2);
        r.Ge_dB=10*log10(r.MSE_start/r.MSE_ss);
        W=readtable(fullfile(folder,[names{a} '_weights.csv']));
        assert(height(W)==2000 && isequal(W.n,T.n),'Poids mal indexes.');
        dw=zeros(2000,5); dw23=zeros(2000,5);
        for k=0:4
            if a==2
                wm=W.(sprintf('w%d_matlab',k));wc=W.(sprintf('w%d_mc',k));
            elseif a==3
                wm=W.(sprintf('w%d_MATLAB',k));wc=W.(sprintf('w%d_MC',k));
            else
                wm=W.(sprintf('w%d_MATLAB',k));wc=W.(sprintf('w%d_A3_MC',k));
                dw23(:,k+1)=W.(sprintf('w%d_A2_MC',k))-wc;
            end
            assert(all(isfinite([wm;wc])),'Poids non fini.');
            dw(:,k+1)=wm-wc;
        end
        r.Ew_max=max(abs(dw(:)));
        if a==4
            dy23=T.y_A2_MC-T.y_A3_MC;
            r.Emax_y_A2_A3=max(abs(dy23));r.MSE_y_A2_A3=mean(dy23.^2);
            r.Ew_max_A2_A3=max(abs(dw23(:)));
            raw=readtable(fullfile(folder,'A3_raw_with_fill.csv'));
            assert(height(raw)==2001,'Il faut 2001 observations brutes A3.');
            assert(all(raw{1,2:end}==0),'Etat initial A3 non nul.');
            assert(isequal(raw.y_raw(2:end),yc) && isequal(raw.e_raw(2:end),ec), ...
                'Les CSV bruts et alignes A3 ne correspondent pas.');
        end
    end
    if a==1
        rows=r;
    else
        rows(a)=r; %#ok<AGROW>
    end
end
metrics=struct2table(rows);
H=readtable(fullfile(folder,'timing_comparison.csv'),'TextType','string');
assert(height(H)==4,'Quatre metadonnees de timing sont attendues.');
cp=zeros(4,1);fm=zeros(4,1);
for a=1:4
    row=startsWith(H.architecture,labels{a});assert(nnz(row)==1);
    cp(a)=H.critical_path_ns(row);fm(a)=H.estimated_fmax_mhz(row);
end
pairs=[2 3;3 4;2 4];glab={'RLA';'RET';'TOTAL'};
base=strings(3,1);candidate=base;G_CP=zeros(3,1);G_f=G_CP;
for j=1:3
    i=pairs(j,1);k=pairs(j,2);base(j)=labels{i};candidate(j)=labels{k};
    G_CP(j)=100*(cp(i)-cp(k))/cp(i);G_f(j)=100*(fm(k)-fm(i))/fm(i);
end
gains=table(glab,base,candidate,G_CP,G_f,'VariableNames', ...
    {'transition','baseline','candidate','G_CP_percent','G_f_percent'});
assert(abs((1-G_CP(1)/100)*(1-G_CP(2)/100)-(1-G_CP(3)/100))<1e-12, ...
    'Les gains CP ne se composent pas correctement.');
writetable(metrics,fullfile(folder,'A0_A3_metrics_recomputed.csv'));
writetable(gains,fullfile(folder,'architecture_gains_recomputed.csv'));
disp(metrics);disp(gains);
disp('GEI1064_METRICS_RECOMPUTED_FROM_ARCHIVED_CSV');
end
