function cross_flow_prepare_vectors(destination)
% Testbench data derived from the already delivered common CSV, not a new input set.
C=fileparts(fileparts(mfilename('fullpath')));
if nargin<1,destination=fullfile(C,'04_CROSS_FLOW','reproductions','code','vectors.txt');end
X=readtable(fullfile(C,'01_CSV','A0_FIR_signals.csv'));
S=readtable(fullfile(C,'01_CSV','A1_LMS_signals.csv'));
W=readtable(fullfile(C,'01_CSV','A1_LMS_weights.csv'));
assert(height(X)==2000 && height(S)==2000 && height(W)==2000);
qs=@(x)min(max(round(x*2^14),-32768),32767);
yr=round(S.y_mc*2^28);hi=floor(yr/65536);lo=yr-hi*65536;
v=[qs(X.x_raw),qs(X.d_ref),hi,lo,round(S.e_mc*2^14)];
for k=0:4,v(:,6+k)=round(W.(sprintf('w%d_mc',k))*2^14);end
fid=fopen(destination,'w');assert(fid>=0);cleanup=onCleanup(@()fclose(fid));
fprintf(fid,'%d %d %d %d %d %d %d %d %d %d\n',v');
fprintf('CROSS_FLOW_VECTORS_READY 2000 samples\n');
end
