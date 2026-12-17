function T=chapter11_inputs
% Recover the already delivered unrounded common input columns; no data duplicate.
C=fileparts(fileparts(mfilename('fullpath')));
S=readtable(fullfile(C,'01_CSV','A0_FIR_signals.csv'));
assert(height(S)==2000 && all(S.n==(0:1999)'));
T=table(S.n,S.x_raw,S.d_ref,'VariableNames',{'n','x','d'});
assert(all(isfinite(T.x)) && all(isfinite(T.d)));
end
