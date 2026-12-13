function preparer_validation_netlist_A0(destination)
% Export exact integer words from frozen MATLAB/MC data; no Model Composer needed.
here=fileparts(mfilename('fullpath'));
project=fileparts(fileparts(here));
if nargin<1, destination=fullfile(tempdir,'GEI1064_A0_validation'); end
if ~isfolder(destination), mkdir(destination); end
T=readtable(fullfile(project,'data','csv','A0_FIR_signals.csv'));
C=readtable(fullfile(project,'data','csv','A0_FIR_coefficients.csv'));
assert(height(T)==2000);
x=round(T.x*2^14);
w=zeros(5,1);
for k=0:4, w(k+1)=round(C.(sprintf('w%d_matlab',k))(1)*2^14); end
x=[x;zeros(8,1);repmat([-32768;32767;0;1;-1;16384;-16384;32766],7,1)];
y=zeros(size(x));
for n=1:numel(x)
 for k=0:min(4,n-1), y(n)=y(n)+w(k+1)*x(n-k); end
end
assert(all(y(1:2000)==round(T.y_matlab*2^28)));
fid=fopen(fullfile(destination,'input.hex'),'w');
fprintf(fid,'%04X\n',uint16(mod(x,2^16)));fclose(fid);
fid=fopen(fullfile(destination,'expected.hex'),'w');
fprintf(fid,'%09X\n',uint64(mod(y,2^36)));fclose(fid);
copyfile(fullfile(here,'A0_corrected_funcsim.v'),destination);
copyfile(fullfile(here,'A0_netlist_tb.sv'),destination);
fprintf('2000 vecteurs officiels et 64 cas limites exportes vers %s\n',destination);
end
