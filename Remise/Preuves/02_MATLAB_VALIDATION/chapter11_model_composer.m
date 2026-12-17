function chapter11_model_composer(mode)
% Native MC simulations, followed by generation of the three SAT/ROUND cases.
if nargin<1,mode='all';end
here=fileparts(mfilename('fullpath'));C=fileparts(here);B=fileparts(C);
rundir=fullfile(B,'Etude_precision','runs');
if ~isfolder(rundir),mkdir(rundir);end
diary(fullfile(rundir,'ModelComposer_execution.log'));
try
 xmcStart;load_system('hdlBasic');
 X=chapter11_inputs;
 names={'P0_ROUND_SAT','P1_ROUND_SAT','P1_TRUNC_SAT','P2_ROUND_SAT', ...
 'P0_ROUND_WRAP','P1_ROUND_WRAP','P1_TRUNC_WRAP','P2_ROUND_WRAP'};
 validation={};
 for a=1:numel(names)
  [path,c]=chapter11_config(names{a});[~,name]=fileparts(path);
  out=sim(name);t=(0:2000)'*50e-9;
  y=values(out.y_mc,t);e=values(out.e_mc,t);w=zeros(2001,5);
  for k=0:4,w(:,k+1)=values(out.(sprintf('w%d_mc',k)),t);end
  assert(y(1)==0 && e(1)==0 && all(w(1,:)==0));
  r=chapter11_reference(X.x,X.d,c);
  dy=y(2:end)-r.y;de=e(2:end)-r.e;dw=w(2:end,:)-r.w;
  err=max(abs([dy;de;dw(:)]));
  if err~=0,save(fullfile(rundir,['mismatch_' names{a} '.mat']),'y','e','w','r','dy','de','dw');end
  assert(err==0,'MC/reference mismatch: %s; max error %.17g',names{a},err);
  validation(end+1,:)={names{a},2000,1,max(abs(dy)),max(abs(de)),max(abs(dw(:))),true}; %#ok<AGROW>
  R=array2table([(0:1999)',t(2:end),y(2:end),e(2:end),w(2:end,:)], ...
   'VariableNames',{'n','time_A3_s','y_MC','e_MC','w0_MC','w1_MC','w2_MC','w3_MC','w4_MC'});
  writetable(R,fullfile(C,'01_CSV',['Chapter11_' names{a} '_MC.csv']));
  save_system(name);close_system(name,0);
  fprintf('CHAPTER11_MC_SIMULATION_PASS %s 2000 samples max_error=0\n',names{a});
 end
 writetable(cell2table(validation,'VariableNames',{'configuration','samples','latency_samples','Emax_y_MC_reference','Emax_e_MC_reference','Ew_max_MC_reference','exact_match'}),fullfile(C,'01_CSV','chapter11_MC_validation.csv'));
 if strcmp(mode,'simulate'),diary off;return;end
 selected={'P0_ROUND_SAT','P1_ROUND_SAT','P2_ROUND_SAT'};
 for a=1:3
  caseName=selected{a};name=['Chapter11_' caseName];
  shortdir=fullfile(tempdir,['GEI1064_C11_' caseName]);if ~isfolder(shortdir),mkdir(shortdir);end
  copyfile(fullfile(C,'00_MODELS','Chapter11',[name '.slx']),fullfile(shortdir,[name '.slx']),'f');
  old=pwd;cd(shortdir);load_system([name '.slx']);open_system(name);
  mw=get_param(name,'ModelWorkspace');
  for v={'Ts','Tbase','Ns','x_project','d_project','A1_source'},assignin('base',v{1},evalin(mw,v{1}));end
  hub=[name '/Model_Composer_Hub'];dut=[name '/A3_RLA_DUT'];netlist=strrep(fullfile(shortdir,'netlist'),'\','/');
  set_param(hub,'TargetDirectory',netlist);vmchub_set_param(hub,dut,'CodeDirectory',netlist);
  vmchub_set_param(hub,dut,'HardwareDescription','VHDL');vmchub_set_param(hub,dut,'PerformAnalysis','Post Synthesis');
  vmchub_set_param(hub,dut,'AnalyzerType','Timing');save_system(name);sim(name);vmcGenerate(name);
  files=dir(fullfile(netlist,'**','*.dcp'));assert(~isempty(files),'No native checkpoint');
  outdir=fullfile(rundir,caseName);if ~isfolder(outdir),mkdir(outdir);end
  fid=fopen(fullfile(outdir,'native_checkpoints.txt'),'w');
  for k=1:numel(files),fprintf(fid,'%s\n',fullfile(files(k).folder,files(k).name));end
  fclose(fid);close_system(name,0);cd(old);
  fprintf('CHAPTER11_MC_GENERATION_PASS %s\n',caseName);
 end
 diary off;
catch err
 disp(getReport(err,'extended','hyperlinks','off'));diary off;rethrow(err);
end
end
function v=values(ts,t)
v=double(ts.Data(:));assert(numel(v)==numel(t) && all(isfinite(v)));
assert(max(abs(ts.Time(:)-t))<1e-15);
end


