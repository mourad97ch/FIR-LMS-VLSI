# Index des preuves — contribution A0

Ce dépôt couvre A0 à ce stade. A1, A2 et A3 ne sont pas déclarées réalisées.
Les chemins ci-dessous sont ceux du dépôt de travail, distincts du ZIP canonique.

| Résultat | Fichier de preuve |
|---|---|
| Architecture et types | `model_composer/A0_FIR/A0_FIR.slx`, `parametres_A0.json` dans le même dossier |
| Référence numérique indépendante | `matlab/A0/A0_FIR_reference.m` |
| Validation MATLAB / MC | `data/csv/A0_FIR_signals.csv`, `model_composer/A0_FIR/validation_A0_Lab_A2.json` |
| Coefficients et formats | `data/csv/A0_FIR_coefficients.csv` |
| Origine des entrées | `data/inputs/provenance_Lab_A2.json` |
| Ressources après synthèse | `synthesis/A0/A0_utilization.rpt` |
| Setup et hold | `synthesis/A0/A0_timing_summary.rpt`, `A0_analysis_constraints.xdc` dans le même dossier |
| Couverture du STA | `synthesis/A0/A0_check_timing.rpt` |
| Chemin critique | `synthesis/A0/A0_critical_paths.rpt`, `A0_cross_probing.txt` dans le même dossier |
| Netlist : 2 064 tests | `synthesis/A0/simulation/A0_netlist_results.csv`, `A0_xsim.log` dans le même dossier |
| Synthèse des vérifications | `synthesis/A0/A0_validation_finale.json`, `RESULTATS_A0.txt` dans le même dossier |
| Figures | `figures/A0/` |
| Rapport individuel A0 | `report/Rapport_A0_FIR_Mourad.docx` |

## Nouveau jeu commun de Haroun

| Preuve | Fichier |
|---|---|
| Source exacte du jeu et commit A1 | `synthesis/A0/common_regenerated/source.json` |
| Simulation MATLAB / Model Composer, 2000 sorties | `synthesis/A0/common_regenerated/A0_FIR_signals.csv` |
| Coefficients fixes | `synthesis/A0/common_regenerated/A0_FIR_coefficients.csv` |
| Metriques et empreintes des preuves | `synthesis/A0/common_regenerated/validation_finale.json` |
| Netlist, 2064 tests sans ecart | `synthesis/A0/common_regenerated/A0_netlist_results.csv`, `A0_common_xsim.log` |
| Graphiques MATLAB et fichier FIG editable | `synthesis/A0/common_regenerated/A0_comparaison_MATLAB_MC.png`, `.fig` |
| Reproduction MC | `matlab/A0/Valider_A0_Jeu_Commun.bat` |

Synthese et STA conserves, non relances ; empreintes du modele, de la
netlist, des contraintes et rapports verifiees identiques aux preuves A0.

Les empreintes des éléments validés figurent dans le JSON de validation.
Certaines désignent des binaires présents localement dans le dossier de preuves,
exclus du dépôt public. Une vérification croisée humaine reste à effectuer
avant l'intégration collective des architectures suivantes.
