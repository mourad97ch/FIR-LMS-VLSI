function chapter11_collect_timing
% Rebuild the hardware CSV and join measured hardware to numerical precision.
C=fileparts(fileparts(mfilename('fullpath')));D=fullfile(C,'03_TIMING_RESOURCES');
cases={'P0','P1','P2'};hardware=[];
for i=1:3
 name=cases{i};F=readtable(fullfile(D,['Chapter11_' name '_frequency.csv']));
 txt=fileread(fullfile(D,['Chapter11_' name '_utilization.rpt']));
 reg=fileread(fullfile(D,['Chapter11_' name '_register_paths.rpt']));
 token=regexp(reg,'Data Path Delay:\s*([\d.]+)ns','tokens','once');
 h=struct('configuration',name,'bits',18-2*i,'rounding','ROUND','overflow_policy','SAT', ...
 'LUT',resource(txt,'Slice LUTs\*?'),'FF',resource(txt,'Slice Registers'), ...
 'DSP',resource(txt,'DSPs'),'BRAM',resource(txt,'Block RAM Tile'), ...
 'wns_ns',F.wns_25_ns,'whs_ns',F.whs_25_ns,'critical_path_ns',F.critical_path_25_ns, ...
 'internal_path_ns',str2double(token{1}),'fmax_projected_mhz',F.fmax_projected_mhz, ...
 'min_period_projected_ns',F.min_period_projected_ns,'clock_period_ns',25,'sample_period_ns',50, ...
 'latency_samples',1,'stage','post-synthesis estimated routing');
 assert(h.wns_ns>=0 && h.whs_ns>=0);
 if i==1,hardware=h;else,hardware(i)=h;end
end
H=struct2table(hardware);writetable(H,fullfile(C,'01_CSV','chapter11_hardware.csv'));
P=readtable(fullfile(C,'01_CSV','chapter11_precision.csv'));
fields={'LUT','FF','DSP','BRAM','wns_ns','whs_ns','critical_path_ns','internal_path_ns','fmax_projected_mhz'};
for k=1:numel(fields),P.(fields{k})=nan(height(P),1);end
P.hardware_stage=repmat("NOT_SYNTHESIZED; numerical policy comparison only",height(P),1);
P.LUT_reduction_vs_P0_percent=nan(height(P),1);P.FF_reduction_vs_P0_percent=nan(height(P),1);
for i=1:3
 row=find(strcmp(P.configuration,[cases{i} '_ROUND_SAT']));
 for k=1:numel(fields),P.(fields{k})(row)=H.(fields{k})(i);end
 P.hardware_stage(row)="native MC post-synthesis estimated routing";
 P.LUT_reduction_vs_P0_percent(row)=100*(1-H.LUT(i)/H.LUT(1));
 P.FF_reduction_vs_P0_percent(row)=100*(1-H.FF(i)/H.FF(1));
end
writetable(P,fullfile(C,'01_CSV','chapter11_precision.csv'));
degradation=100*(P.MSE_ss/P.MSE_ss(1)-1);
admissible=P.SNRq_dB>=55 & degradation<=5 & P.N_overflow==0 & P.wns_ns>=0 & P.whs_ns>=0;
selected=strcmp(P.configuration,'P1_ROUND_SAT');
dec=table(P.configuration,repmat(55,height(P),1),repmat(5,height(P),1),degradation,admissible,selected, ...
 repmat("local engineering proposal; team approval not claimed",height(P),1), ...
 'VariableNames',{'configuration','SNRq_threshold_dB','max_MSEss_degradation_percent','observed_degradation_percent', ...
 'numerical_and_timing_admissible','selected_proposal','criteria_status'});
writetable(dec,fullfile(C,'01_CSV','chapter11_precision_decision.csv'));
disp(H);disp('CHAPTER11_COLLECT_TIMING_PASS');
end
function n=resource(txt,label)
v=regexp(txt,['\|\s*' label '\s*\|\s*(\d+)'],'tokens','once');assert(~isempty(v));n=str2double(v{1});
end
