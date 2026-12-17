function [model,c]=chapter11_config(caseName,modelFolder)
% Reproducible numeric-only configuration of a copy of the frozen A3 model.
% All delays, ports, connections and full precision arithmetic are preserved.
here=fileparts(mfilename('fullpath'));canonical=fileparts(here);
if nargin<2,modelFolder=fullfile(canonical,'00_MODELS','Chapter11');end
if ~isfolder(modelFolder),mkdir(modelFolder);end
c=chapter11_cases(caseName);name=['Chapter11_' caseName];model=fullfile(modelFolder,[name '.slx']);
assert(~bdIsLoaded(name),'Close this model before configuring it again');
copyfile(fullfile(canonical,'00_MODELS','A3_RLA_Retimed.slx'),model,'f');
load_system(model);dut=[name '/A3_RLA_DUT'];
% Feed the unrounded common doubles to the gateway in every precision case.
% Reusing the old 16-bit workspace would introduce double rounding in P1/P2.
T=chapter11_inputs;
mw=get_param(name,'ModelWorkspace');assignin(mw,'Ns',2001);
assignin(mw,'x_project',[(0:2000)'*50e-9,[T.x;0]]);
assignin(mw,'d_project',[(0:2000)'*50e-9,[T.d;0]]);
blocks={[dut '/GW_x'],[dut '/GW_d'],[dut '/Q_y'],[dut '/Q_e']};
for tap=0:4,blocks{end+1}=[dut sprintf('/Mise_a_jour_LMS/Q_w%d',tap)];end
for k=1:numel(blocks)
 b=blocks{k};bn=get_param(b,'Name');I=c.Iw;
 if strcmp(bn,'GW_x'),I=c.Ix;elseif strcmp(bn,'GW_d'),I=c.Id;
 elseif strcmp(bn,'Q_y'),I=c.Iy;elseif strcmp(bn,'Q_e'),I=c.Ie;end
 rnd='Round  (unbiased: +/- Inf)';if strcmp(c.rounding,'TRUNC'),rnd='Truncate';end
 ov='Saturate';if strcmp(c.overflow,'WRAP'),ov='Wrap';end
 set_param(b,'n_bits',num2str(c.L),'bin_pt',num2str(c.L-I),'quantization',rnd,'overflow',ov);
 assert(strcmp(get_param(b,'n_bits'),num2str(c.L)) && strcmp(get_param(b,'bin_pt'),num2str(c.L-I)));
end
% Exact power-of-two constant remains at its frozen 16/14 representation.
% No quantizer is added at products or sums; they keep natural guard bits.
hub=[name '/Model_Composer_Hub'];set_param(hub,'TargetDirectory',['./netlist_' caseName]);
vmchub_set_param(hub,name,'SelectSubsystem',0);
vmchub_set_param(hub,dut,'SelectSubsystem',1);
vmchub_set_param(hub,dut,'FPGAClockPeriod','25');
vmchub_set_param(hub,dut,'SimulinkSystemPeriod','2.5e-8');
save_system(name,model);
end

