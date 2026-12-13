# A1 - FIR-LMS conventionnel de Haroun

## Contrat vérifié dans l'énoncé

`Projet de session.pdf`, sections 1.5, 1.8, 1.10 et 4 : cinq taps,
2000 échantillons, mu = 0,25, coefficients initiaux nuls, entrées Fix16,14.
L'ancien coefficient sert à calculer y ; l'erreur sert à la mise à jour
pour l'échantillon suivant. La configuration officielle candidate adapte
les 2000 échantillons : aucun gel automatique après 300 échantillons.
Ts = 50 ns ; cible xc7k160tfbg676-3 ; Tclk = 25 ns repris du contrat A0.

Le projet demande de s'inspirer des Labs A ET B (§2.2) et de reproduire les
expériences pertinentes lorsque les conditions diffèrent (§2.9).

## Statut exact

- Référence entière indépendante et deuxième implémentation numérique écrites.
- Tests dirigés candidats exécutés sous MATLAB R2025a ; ce n'est pas le flot imposé.
- Les résultats antérieurs avec Ntrain=300 sont archivés comme candidat rejeté.
- Le dépôt fournit x sur 2000 points et d sur 300 points seulement.
- `valider_A1` refuse explicitement ce jeu incomplet ; pas de PASS officiel.
- Model Composer 2022.2 et MATLAB R2021a/R2021b absents de ce poste.
- Aucun modèle Model Composer exécuté ni résultat officiel A1 sur 2000 données.
- Modèle numérique `A1_LMS_Simulink_R2025a.slx` exécuté : zéro écart y/e/w
  sur 2000 points de démonstration et sur le préfixe disponible de 300 points.
- Variante VHDL directe séparée, simulée sur les 2000 points de démonstration ;
  résultats Vivado dans `synthesis/A1/vivado_direct` (pas des résultats MC).

## Politique numérique candidate, distincte d'une exigence de l'énoncé

Entrées, mu et états des coefficients : Fix16,14 avec saturation et arrondi
au plus proche, égalités loin de zéro. Somme FIR : Fix36,28 pleine précision.
L'estimation est convertie en Fix16,14 avant soustraction ; erreur Fix16,14.
Le produit mu*e*x reste en pleine précision avant l'addition au coefficient,
puis le résultat est converti en Fix16,14. Ces choix devront être reportés
dans le modèle MC et comparés à une référence haute précision ; ils ne
reproduisent pas automatiquement les formats Q1.7/Q1.15 de B2.

## Exécution

Dans MATLAB : ajouter ce dossier au path, puis `tests_A1` pour les tests dirigés.
`valider_A1` nécessite les 2000 références désirées officielles.

`valider_A1_Simulink_demo` construit et simule le modèle disponible R2025a.
Ses CSV/figures sont dans `synthesis/A1/demo_simulink`. Le tirage est figé
par rng(1064,'twister') ; il ne remplace pas le jeu officiel.
Pour le flot VHDL alternatif : appeler `preparer_vecteurs_RTL`, puis les
scripts PowerShell `run_RTL.ps1` et `run_netlist.ps1` sous `synthesis/A1`.
`build_A1_vivado.tcl` génère la synthèse et le STA alternatifs.
La procédure de migration est décrite dans `MIGRATION_MODEL_COMPOSER.md`.

## Compléments préparés pour le flot imposé

`creer_A1_ModelComposer(dataset,scope)` construit les blocs HDL natifs sur
un poste MC 2022.2 + R2021a/b ; `valider_A1_ModelComposer(dataset,scope)`
exécute la simulation, exporte les CSV y/e/poids et les métriques complètes.
Le MAT d'entrée contient x et d, tous deux finis et de longueur 2000.
`scope` vaut `demo` ou `official` selon la provenance réelle du fichier.
La référence est toujours régénérée. Ces deux scripts n'ont pas été
exécutés dans MC sur ce poste : ce statut est conservé explicitement.

La conversion des blocs utilise l'arrondi symétrique loin de zéro décrit
par AMD UG1483 2022.2 :
https://docs.amd.com/r/2022.2-English/ug1483-model-composer-sys-gen-user-guide/Convert

`A1_numeric_analysis(dataset)` compare le candidat fixe à une référence
haute précision sur les mêmes entrées quantifiées, exporte la dynamique
des nœuds, les six premières itérations et les saturations observées.
Résultats DEMO : Emax_y = 0,0001932758568 ; SNRq = 79,0683 dB ; zéro
saturation observée dans les conversions instrumentées.
La matrice `synthesis/A1/A1_completion_matrix.csv` distingue les preuves
disponibles des essais MC/officiels et vérifications humaines restants.

Les CSV candidats ne doivent pas être renommés en CSV de validation MC.
Les noms canoniques attendus après validation réelle sont
`01_CSV/A1_LMS_signals.csv` et `01_CSV/A1_LMS_weights.csv`.
Le modèle attendu est `00_MODELS/A1_LMS.slx`.

## Restant pour la livraison de la partie A1

1. Obtenir le signal désiré officiel sur 2000 points, sans l'inventer.
2. Construire/simuler le DUT MC 2022.2 sous R2021a/R2021b, exportant y, e, cinq poids.
3. Comparer MC à la référence sur les 2000 points et exporter Emax/MAE/MSE et poids.
4. Mesurer MSE_start sur 1–200, MSE_ss sur 1801–2000 et Ge.
5. Synthétiser, caractériser ressources, latence, pire chemin et cross-probing.
6. Comparer A0–A1 et rédiger l'analyse de boucle Tloop ≈ NM*TM + NA*TA.
