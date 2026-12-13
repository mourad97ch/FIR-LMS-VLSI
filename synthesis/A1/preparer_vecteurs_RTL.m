function preparer_vecteurs_RTL(dataset)
here=fileparts(mfilename('fullpath'));root=fileparts(fileparts(here));
addpath(fullfile(root,'matlab','A1'));
if nargin<1,dataset=fullfile(here,'demo_simulink','demo_inputs.mat');end
load(dataset,'x','d','cfg');
r=A1_FIR_LMS_reference(x,d,cfg);
f=fopen(fullfile(here,'rtl','vectors.txt'),'w');assert(f~=-1);
for n=1:cfg.Ns
    yi=round(r.y(n)*2^28);hi=floor(yi/65536);lo=yi-hi*65536;
    row=[round(r.x(n)*2^14),round(r.d(n)*2^14),hi,lo,round(r.e(n)*2^14),round(r.w_after(n,:)*2^14)];
    fprintf(f,'%d %d %d %d %d %d %d %d %d %d\n',row);
end
fclose(f);
end
