function [q,saturations] = A1_quantize(x)
% Conversion signee Fix16,14, arrondi des egalites loin de zero.
validateattributes(x,{'numeric'},{'real','finite'});
v=round(double(x)*2^14);
saturations=nnz(v < -32768 | v > 32767);
q=min(max(v,-32768),32767)/2^14;
end
