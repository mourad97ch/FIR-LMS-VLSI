function r = A1_FIR_LMS_double_model(x,d,cfg)
% Deuxieme implementation par operations reelles + conversions explicites.
% La reference entiere reste independante du modele Simulink/Model Composer.
x=A1_quantize(x(:)); d=d(:);N=numel(x); w=A1_quantize(cfg.coefficients_initial(:));
mu=A1_quantize(cfg.mu);history=zeros(5,1);
r.y=zeros(N,1);r.e=nan(N,1);r.w_before=zeros(N,5);r.w_after=zeros(N,5);
for n=1:N
    history=[x(n);history(1:4)];r.w_before(n,:)=w';
    product=history.*w;
    s=product(1);for k=2:5,s=s+product(k);end
    r.y(n)=s;
    if isfinite(d(n)),e=A1_quantize(A1_quantize(d(n))-A1_quantize(s));r.e(n)=e;
    else,e=0;end
    if n<=cfg.Ntrain,w=A1_quantize(w+(mu*e)*history);end
    r.w_after(n,:)=w';
end
end
