function results = A1_LMS_reference(x,d,cfg)
% Point d'entree au nom logique demande dans l'enonce.
% Voir A1_FIR_LMS_reference.m pour la politique numerique exacte.
if nargin<3,cfg=A1_config;end
results=A1_FIR_LMS_reference(x,d,cfg);
end
