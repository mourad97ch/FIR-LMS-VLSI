function y = A0_FIR_reference(x, w)
%A0_FIR_REFERENCE FIR causal a cinq coefficients constants, historique nul.
% y(n) = sum_{k=0}^4 w(k+1)*x(n-k), x(n)=0 avant le premier echantillon.
% x et w : valeurs numeriques reelles (pas des mots binaires).
% Appliquer en amont les conversions Fix16,14 retenues pour Gateway In.
% A0 garde produits et sommes en pleine precision : aucune conversion
% interne n'est ajoutee. Les conversions Fix16,14 sont faites en amont.
% Le jeu officiel contient 2000 valeurs. Les petits vecteurs sont permis
% ici pour verifier la causalite, l'ordre des coefficients et les bords.
validateattributes(x, {'numeric'}, {'vector','real','finite','nonempty'});
validateattributes(w, {'numeric'}, {'vector','real','finite','numel',5});
x = double(x(:));
w = double(w(:));
y = zeros(size(x));
history = zeros(5,1);
for n = 1:numel(x)
    history = [x(n); history(1:4)];
    y(n) = sum(w .* history);
end
end
