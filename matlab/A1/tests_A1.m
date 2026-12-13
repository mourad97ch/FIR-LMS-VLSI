function tests_A1
% Tests diriges independants des 2000 donnees de projet.
c=A1_config;c.Ns=20;c.Ntrain=20;
r=A1_FIR_LMS_reference(zeros(20,1),ones(20,1),c);
assert(all(r.y==0) && all(r.w_after(:)==0),'Entree nulle');
c.mu=0;r=A1_FIR_LMS_reference(ones(20,1),ones(20,1),c);
assert(all(r.w_after(:)==0),'Pas nul');
c.mu=.25;c.Ntrain=1;
r=A1_FIR_LMS_reference([1;zeros(19,1)],[1;nan(19,1)],c);
assert(r.y(1)==0 && r.w_after(1,1)==.25 && all(r.w_after(:,1)==.25));
c.Ntrain=20;
x=repmat([-2;2-2^-14;0;2^-14;-2^-14],4,1);d=flipud(x);
r=A1_FIR_LMS_reference(x,d,c);s=A1_FIR_LMS_double_model(x,d,c);
assert(isequal(r.y,s.y) && isequal(r.w_after,s.w_after),'Bornes');
[q,sat]=A1_quantize([-3,-2,-.5*2^-14,.5*2^-14,2,3]);
assert(isequal(q,[-2,-2,-2^-14,2^-14,2-2^-14,2-2^-14]) && sat==3);
bad=false;try,A1_FIR_LMS_reference([0;1],[0;nan],c);catch,bad=true;end
assert(bad,'Une reference absente pendant adaptation doit etre refusee');
fprintf('A1_TESTS_PASS: zero, mu=0, une mise a jour, gel, bornes, arrondi, saturation, donnees manquantes.\n');
end
