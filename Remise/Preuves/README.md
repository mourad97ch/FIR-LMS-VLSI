# FIR–LMS — Remise GEI1064

**Équipe** — Mourad Chrami, Haroun Azzabi, Mohamed Aziz Amiri et Hatem Chaabane. [Dépôt GitHub public](https://github.com/mourad97ch/FIR-LMS-VLSI)

**Outils** — MATLAB R2021b, Vitis Model Composer 2022.2 et Vivado 2022.2.2. Cible xc7k160tfbg676-3, horloge de 25 ns et échantillon toutes les 50 ns.

## Modèles

- A0 — [FIR fixe](00_MODELS/A0_FIR.slx)
- A1 — [LMS](00_MODELS/A1_LMS.slx)
- A2 — [Relaxed look-ahead](00_MODELS/A2_RLA_D1_5_D2_3.slx)
- A3 — [Retiming](00_MODELS/A3_RLA_Retimed.slx)
- Version retenue — [A3 avec précision P1](00_MODELS/Chapter11/Chapter11_P1_ROUND_SAT.slx)

## Refaire les calculs

Ouvrir la racine du ZIP dans MATLAB, puis exécuter

```matlab
addpath('02_MATLAB_VALIDATION')
compute_project_metrics
chapter11_analysis
cross_flow_analysis
```

L’[index des preuves](EVIDENCE_INDEX.md) indique où trouver les CSV, les rapports Vivado, les vérifications, les fiches et les coûts. Les résultats A3/P1 portent sur 2 000 échantillons et sur le timing avant routage.

La [licence MIT](LICENSE) permet de réutiliser le code couvert en conservant la mention de droit d’auteur et le texte de la licence. Les contenus du cours et les bibliothèques AMD et MathWorks gardent leurs propres conditions.
