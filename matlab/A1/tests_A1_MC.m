function tests_A1_MC
% Tests diriges du modele natif livre, sans modifier son fichier.
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
file=fullfile(root,'model_composer','A1_LMS','A1_LMS.slx');
load_system(file);mw=get_param('A1_LMS','ModelWorkspace');
oldx=evalin(mw,'x_project');oldd=evalin(mw,'d_project');
cleanup=onCleanup(@()restore(mw,oldx,oldd));
c=A1_config;t=(0:c.Ns-1)'*c.Ts;lsb=2^-14;
X=zeros(c.Ns,3);D=repmat(.5*(-1).^(0:c.Ns-1)',1,3);
X([1 17 101 901],2)=[.5;-.5;lsb/2;-lsb/2];
X(:,3)=repmat([-2;2-lsb;0;lsb;-lsb],400,1);
names={'zero_input';'signed_impulses_ties';'signed_bounds'};
max_error=zeros(3,1);latency_samples=zeros(3,1);
for j=1:3
 assignin(mw,'x_project',[t X(:,j)]);assignin(mw,'d_project',[t D(:,j)]);
 r=A1_LMS_reference(X(:,j),D(:,j),c);o=sim('A1_LMS');
 actual=[double(o.y_mc.Data(:)),double(o.e_mc.Data(:))];
 for k=0:4,ts=o.(sprintf('w%d_mc',k));actual(:,k+3)=double(ts.Data(:));end
 expected=[r.y r.e r.w_after];max_error(j)=max(abs(actual(:)-expected(:)));
 assert(max(abs(o.y_mc.Time(:)-t))<1e-15,'Horodatages incorrects');
 assert(max_error(j)==0,'Ecart modele natif / reference');
end
T=table(names,repmat(c.Ns,3,1),max_error,latency_samples, ...
 'VariableNames',{'test_case','samples','max_error_all_seven_outputs','latency_samples'});
writetable(T,fullfile(root,'synthesis','A1','MC_regenerated','directed_MC_tests.csv'));
disp('A1_DIRECTED_MC_PASS: 3 cas, 6000 vecteurs, sept sorties exactes');
end
function restore(mw,x,d)
assignin(mw,'x_project',x);assignin(mw,'d_project',d);
end
