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

## A2 natif Model Composer

| Preuve | Fichier |
|---|---|
| Modele A2 | `model_composer/A2_RLA/A2_RLA_D1_5_D2_3.slx` |
| Comparaison y/e et poids sur 2000 points | `synthesis/A2/MC_regenerated/A2_signals.csv`, `A2_weights.csv` |
| Metriques de simulation | `synthesis/A2/MC_regenerated/metrics.json` |
| Netlist native, 2000 comparaisons sans ecart | `synthesis/A2/MC_regenerated/A2_MC_netlist_results.csv`, `A2_MC_netlist_check.log` |
| Synthese, timing et empreintes | `synthesis/A2/MC_regenerated/hardware_metrics.json` |
| Graphique MATLAB et schema | `synthesis/A2/MC_regenerated/A2_comparaison_MC.png`, `A2_datapath.png` |
| Ressources et STA bruts | `synthesis/A2/MC_regenerated/A2_MC_utilization.rpt`, `A2_MC_timing_summary.rpt` |

Les empreintes des éléments validés figurent dans le JSON de validation.
Certaines désignent des binaires présents localement dans le dossier de preuves,
exclus du dépôt public. Une vérification croisée humaine reste à effectuer
avant l'intégration collective des architectures suivantes.
