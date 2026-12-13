function [x,d,cfg,source] = A1_load_dataset(file,scope)
% Import explicite, sans reconstruction arbitraire des valeurs desirees.
% MAT attendu : vecteurs x et d, tous deux de longueur 2000.
% scope='demo', 'regenerated' ou 'official' selon la provenance.
if nargin<2,scope='demo';end
assert(any(strcmp(scope,{'demo','regenerated','official'})),'A1:scope','Scope invalide');
assert(isfile(file),'A1:dataset_missing','Fichier de donnees introuvable');
s=load(file);assert(isfield(s,'x') && isfield(s,'d'),'A1:dataset_fields','Le MAT doit contenir x et d');
validateattributes(s.x,{'numeric'},{'real','vector','finite','numel',2000});
validateattributes(s.d,{'numeric'},{'real','vector','finite','numel',2000});
x=double(s.x(:));d=double(s.d(:));cfg=A1_config;
assert(numel(x)==2000 && numel(d)==2000,'A1:dataset_length','x et d doivent contenir 2000 points');
assert(all(isfinite(x)) && all(isfinite(d)),'A1:dataset_finite','References non finies interdites');
source=struct('path',char(file),'scope',scope,'samples',2000, ...
    'sha256',A1_sha256(file),'reference_regenerated',true);
if isfield(s,'source'),source.generation=s.source;end
end
