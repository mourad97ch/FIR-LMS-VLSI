# A1 - FIR-LMS conventionnel de Haroun

## Jeu complet régénéré depuis la méthode du cours

L'utilisateur précise que le professeur n'a pas distribué de jeu complet.
Les deux vecteurs x et d sont donc régénérés ensemble, pas complétés à partir
des 300 anciennes références. Les fichiers sont dans
`data/inputs/common_regenerated/common_inputs.mat` et `common_inputs.csv`.
La provenance et l'empreinte CSV sont dans `provenance.json`.

Le générateur `generer_jeu_commun` reprend la méthode de FIR_LMS_EQ_2.m :
signal désiré 0,5*sign(2*randn+1), canal à cinq coefficients fourni, bruit
randn*10^(-10). La graine est fixée à 1064 pour rendre le tirage reproductible.
Le paramètre source s'appelle SNR=10, mais sa formule n'est pas celle d'un
SNR de 10 dB : le SNR obtenu est mesuré dans la provenance. La formule
historique est conservée explicitement, sans correction cachée.

Les 2000 x ET les 2000 d régénérés doivent être repris ensemble pour A0–A3.
Les résultats historiques restent dans demo_simulink et ne sont pas ceux du
nouveau jeu. L'A0 MATLAB est recalculé séparément sur ce nouveau jeu ; aucune
nouvelle simulation A0 Model Composer n'est prétendue.

## Exécution avec les outils disponibles

Dans MATLAB R2025a, depuis la racine du dépôt :

```matlab
addpath('matlab/A1');
valider_A1;
```

Le script génère le jeu deux fois et compare son empreinte CSV, construit
et simule A1, contrôle y/e/les cinq poids et les horodatages, exporte les
CSV/figures, prépare les vecteurs VHDL et analyse la quantification.
Les résultats se trouvent dans `synthesis/A1/common_regenerated`.
La référence entière indépendante est A1_LMS_reference (implémentation dans
A1_FIR_LMS_reference). Les poids exportés sont w(n) après mise à jour ; le FIR
utilise w(n-1). L'adaptation reste active sur les 2000 échantillons.

## Politique numérique

Entrées, mu et états de poids : Fix16,14 signé, arrondi au plus proche avec
égalités loin de zéro, saturation. Produits FIR Fix32,28 ; sortie Fix36,28.
La sortie est convertie en Fix16,14 avant soustraction ; erreur Fix16,14.
Les corrections restent en pleine précision jusqu'à l'addition au poids,
puis conversion de la somme en Fix16,14. Ces formats internes sont un choix
documenté de ce candidat, pas une obligation de tous les nœuds de l'énoncé.

## Variante VHDL directe

Dans MATLAB :

```matlab
addpath('synthesis/A1');
preparer_vecteurs_RTL('data/inputs/common_regenerated/common_inputs.mat');
```

Puis exécuter synthesis/A1/run_RTL.ps1 et run_netlist.ps1. La synthèse
existante dans vivado_direct concerne le même circuit, indépendant du jeu
d'entrée. build_A1_vivado.tcl permet de la régénérer. Les journaux distinguent
les comparaisons fonctionnelles d'un PASS de timing : le STA global échoue.

## Flot Model Composer préparé, exécution restant à réaliser

Sur Model Composer 2022.2 avec MATLAB R2021a/b :

```matlab
addpath('matlab/A1');
dataset='data/inputs/common_regenerated/common_inputs.mat';
valider_A1_ModelComposer(dataset,'regenerated');
```

Le générateur crée les blocs HDL natifs et le validateur calcule les CSV et
métriques MC après une simulation réelle. Ces scripts refusent R2025a.
Ils n'ont pas été exécutés dans MC sur ce poste. Le modèle R2025a ne doit
pas être renommé A1_LMS.slx pour faire croire à un modèle MC validé.
Les sorties MC réussies iront sous synthesis/A1/MC_regenerated.

Le choix d'arrondi suit AMD UG1483 2022.2 :
https://docs.amd.com/r/2022.2-English/ug1483-model-composer-sys-gen-user-guide/Convert

Le jeu complet n'est plus bloquant. Restent l'exécution/synthèse/cross-probing
du modèle MC dans l'environnement compatible et la vérification humaine
prévue avec l'équipe. Les résultats Simulink/VHDL ne les remplacent pas.
