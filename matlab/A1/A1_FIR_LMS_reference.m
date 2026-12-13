function r = A1_FIR_LMS_reference(x,d,cfg)
% Reference entiere exacte du candidat A1, sans dependance a Simulink/fi.
% y: somme pleine precision Fix36,28.
% e: sat16(round(d - Convert16_14(y))).
% W(n+1): sat16(round(W(n)+mu*e(n)*x_vector(n))).
% x/d/mu/W : Fix16,14. Coefficients anciens utilises pour y(n).
% d peut etre absent apres l'apprentissage : NaN signifie inconnu, pas zero.
x=double(x(:)); d=double(d(:)); N=numel(x);
assert(N>=1 && numel(d)==N,'A1:dimension','Dimensions incompatibles');
assert(cfg.taps==5 && cfg.Ntrain<=N && cfg.Ntrain>=0 && cfg.Ntrain==fix(cfg.Ntrain));
assert(all(isfinite(x)) && all(isfinite(d(1:cfg.Ntrain))), ...
    'A1:missing_training_reference','Reference desiree manquante pendant apprentissage');
assert(all(isfinite(d) | isnan(d)),'A1:reference','Reference infinie interdite');
[xq,sx]=A1_quantize(x); [muq,sm]=A1_quantize(cfg.mu);
[wq,sw]=A1_quantize(cfg.coefficients_initial(:));
assert(numel(wq)==5 && sm==0,'A1:config','Configuration invalide');
X=int64(round(xq*2^14)); M=int64(round(muq*2^14)); W=int64(round(wq*2^14));
hist=zeros(5,1,'int64');
r.y=zeros(N,1);r.e=nan(N,1);r.w_before=zeros(N,5);r.w_after=zeros(N,5);
r.x=xq;r.d=nan(N,1);r.training=(1:N)'<=cfg.Ntrain;
known=isfinite(d);r.d(known)=A1_quantize(d(known));
r.y_conversion_saturations=0;r.error_saturations=0;r.coefficient_saturations=sw;
for n=1:N
    hist=[X(n);hist(1:4)];
    r.w_before(n,:)=double(W)'/2^14;
    yacc=sum(hist.*W); % entier de produit, 28 bits fractionnaires
    r.y(n)=double(yacc)/2^28;
    Yraw=round(double(yacc)/2^14);
    r.y_conversion_saturations=r.y_conversion_saturations+nnz(Yraw < -32768 | Yraw > 32767);
    Y=min(max(Yraw,-32768),32767);
    if known(n)
        eraw=round(r.d(n)*2^14)-Y;
        r.error_saturations=r.error_saturations+nnz(eraw < -32768 | eraw > 32767);
        E=int64(min(max(eraw,-32768),32767));r.e(n)=double(E)/2^14;
    else
        E=int64(0); % non utilise quand training=0 ; e reste inconnu
    end
    if r.training(n)
        % Au maximum 2^45 pour le produit : calcul exact en int64.
        numer=M.*E.*hist;
        next=round(double(W)+double(numer)/2^28);
        r.coefficient_saturations=r.coefficient_saturations+nnz(next < -32768 | next > 32767);
        W=int64(min(max(next,-32768),32767));
    end
    r.w_after(n,:)=double(W)'/2^14;
end
r.input_saturations=sx;r.mu_quantized=muq;r.cfg=cfg;
end
