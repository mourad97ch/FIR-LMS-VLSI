# GEI1064 — Projet de session FIR–LMS

Mourad Chrami, Haroun Azzabi, Mohamed Aziz Amiri et Hatem Chaabane.

[Dépôt public](https://github.com/mourad97ch/FIR-LMS-VLSI)

MATLAB R2021b, Vitis Model Composer 2022.2 et Vivado 2022.2.2. Cible xc7k160tfbg676-3. Le jeu commun compte 2 000 points. Tclk = 25 ns et Ts = 50 ns.

## Modèles

- A0 : 00_MODELS/A0_FIR.slx
- A1 : 00_MODELS/A1_LMS.slx
- A2 : 00_MODELS/A2_RLA_D1_5_D2_3.slx
- A3 : 00_MODELS/A3_RLA_Retimed.slx
- A3/P1 : 00_MODELS/Chapter11/Chapter11_P1_ROUND_SAT.slx

## Reprise

Dans MATLAB, ouvrir la racine du dossier de preuves et ajouter 02_MATLAB_VALIDATION au chemin. Exécuter compute_project_metrics pour les comparaisons A0–A3, chapter11_analysis pour la précision et cross_flow_analysis pour les flots. SOURCE_MAP.md détaille la reproduction des expériences HLS et VHDL. Lancer 05_TEAM_BCAPG/recalcul_controles.py avec Python 3 pour reproduire les cinq contrôles documentés.

Les dossiers 01_CSV à 07_ECONOMICS_RESEARCH regroupent données, scripts, timing, autres flots, contrôles techniques, provenance, économie et recherches. EVIDENCE_INDEX.md relie ces résultats au rapport.

La candidate A3/P1 est évaluée après synthèse sur le jeu commun. Le routage de la candidate, la carte et la puissance ne sont pas mesurés. Le budget R1 est reconstruit rétrospectivement.
