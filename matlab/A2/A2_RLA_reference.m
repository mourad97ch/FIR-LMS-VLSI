function r = A2_RLA_reference(x,d)
% Shanbhag-Parhi RLA with D1=5, D2=3 and all three gradient terms.
% Rows are n=0..N-1. The exported weights are the newly computed W(n).
validateattributes(x,{'numeric'},{'real','vector','finite','nonempty'});
validateattributes(d,{'numeric'},{'real','vector','finite','numel',numel(x)});
S=2^14; U=2^16; D1=5; D2=3; N=numel(x);
clip=@(v) min(max(v,-32768),32767);
X=clip(round(double(x(:))*S)); D=clip(round(double(d(:))*S));
history=zeros(1,5);
W=zeros(N+D2,5); G=zeros(N+D1+D2-1,5);
r=struct('x',X/S,'d',D/S,'y',zeros(N,1),'e',zeros(N,1), ...
    'w_before',zeros(N,5),'w_after',zeros(N,5),'saturations',[0 0 0]);
for j=1:N
    history=[X(j),history(1:4)];
    old=W(j,:);
    rawY=sum(history.*old);
    y16=round(rawY/S);
    rawE=D(j)-clip(y16);
    E=clip(rawE);
    G(j+D1+D2-1,:)=E.*history;
    rawW=round((old*U+sum(G(j:j+D2-1,:),1))/U);
    updated=clip(rawW);
    W(j+D2,:)=updated;
    r.y(j)=rawY/S^2;
    r.e(j)=E/S;
    r.w_before(j,:)=old/S;
    r.w_after(j,:)=updated/S;
    r.saturations=r.saturations+[nnz(y16~=clip(y16)),nnz(E~=rawE),nnz(rawW~=updated)];
end
end
