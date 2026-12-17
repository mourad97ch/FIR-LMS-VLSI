function r=chapter11_reference(x,d,c)
% A3 aligned logical recurrence: D1=5, D2=3, mu=1/4. No retiming change.
% HP: double arithmetic, no rounding/clipping; fixed: quantizers at original nodes.
N=numel(x);x=double(x(:));d=double(d(:));
W=zeros(N+3,5);G=zeros(N+7,5);h=zeros(1,5);
counts=zeros(1,9); % x,d,Qy,Qe,Qw0..Qw4; before overflow handling, after rounding.
r.y=zeros(N,1);r.e=zeros(N,1);r.w=zeros(N,5);r.z=zeros(N,35);
r.names={'x','d','y','e','mu_e','p0','p1','p2','p3','p4', ...
 'a0','a1','a2','a3','a4','dw0','dw1','dw2','dw3','dw4', ...
 'w0','w1','w2','w3','w4','g0','g1','g2','g3','g4', ...
 'accw0','accw1','accw2','accw3','accw4'};
for j=1:N
 [xx,nx]=q(x(j),c.L,c.Ix,c);[dd,nd]=q(d(j),c.L,c.Id,c);
 h=[xx,h(1:4)];old=W(j,:);p=h.*old;a=cumsum(p);yy=a(5);
 [yq,ny]=q(yy,c.L,c.Iy,c);[ee,ne]=q(dd-yq,c.L,c.Ie,c);
 gg=ee*h;G(j+7,:)=gg;dw=sum(G(j:j+2,:),1)/4;acc=old+dw;
 [new,nw]=q(acc,c.L,c.Iw,c);W(j+3,:)=new;
 counts=counts+[nx,nd,ny,ne,nw];
 r.y(j)=yy;r.e(j)=ee;r.w(j,:)=new;
 r.z(j,:)=[xx,dd,yy,ee,ee/4,p,a,dw,new,gg/4,acc];
end
r.overflow_counts=counts;r.N_overflow=sum(counts);r.samples=N;
end
function [v,n]=q(v,L,I,c)
if c.HP,n=zeros(size(v));return;end
F=L-I;s=2^F;
if strcmp(c.rounding,'ROUND'),u=round(v*s);else,u=floor(v*s);end
lo=-2^(L-1);hi=2^(L-1)-1;n=double(u<lo | u>hi);
if strcmp(c.overflow,'SAT'),u=min(max(u,lo),hi);else,u=mod(u-lo,2^L)+lo;end
v=u/s;
end
