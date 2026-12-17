# Provenance et correspondance cross-flow

Les archives originales et les reproductions ne sont jamais confondues. Les deux PDF canoniques exportent des extraits inchangés des rapports originaux ; les fichiers bruts complets sont conservés dans origins/.

## LABA_E2_TREE16_HIST
- Propriétaire/origine : Synthese equipe Labs A, E2 tree16
- Statut : original
- Ligne CSV : implementation_id = LABA_E2_TREE16_HIST
- Rapports : 04_CROSS_FLOW/origins/HLS_e2_tree16_csynth.rpt
- Classe : C ; comparable directement : False
- Réserves : Best worst-case throughput among the five retrieved cosim-Pass candidates; not a claim about unverified candidates

## LABB_B3_HIST
- Propriétaire/origine : Lab B3 Mourad
- Statut : original
- Ligne CSV : implementation_id = LABB_B3_HIST
- Rapports : 04_CROSS_FLOW/origins/LabB_Mourad_timing.rpt;04_CROSS_FLOW/origins/LabB_Mourad_utilization.rpt
- Classe : C ; comparable directement : False
- Réserves : 100 Mech/s is requested, not achieved; Fmax is same-constraint WNS approximation only; I/O incompletely constrained

## HLS_BASE_COMMON
- Propriétaire/origine : controlled adaptation of Lab A FIR/LMS
- Statut : reproduced controlled adaptation
- Ligne CSV : implementation_id = HLS_BASE_COMMON
- Rapports : 04_CROSS_FLOW/reproductions/HLS_BASE_timing_summary.rpt;04_CROSS_FLOW/reproductions/HLS_BASE_utilization.rpt
- Classe : B ; comparable directement : False
- Réserves : input/output half-cycle contract; same clock at synthesis; latency and protocol are architectural differences; BASE cannot sustain Ts50

## HLS_PARALLEL_COMMON
- Propriétaire/origine : controlled adaptation of Lab A FIR/LMS
- Statut : reproduced controlled adaptation
- Ligne CSV : implementation_id = HLS_PARALLEL_COMMON
- Rapports : 04_CROSS_FLOW/reproductions/HLS_PARALLEL_timing_summary.rpt;04_CROSS_FLOW/reproductions/HLS_PARALLEL_utilization.rpt
- Classe : A ; comparable directement : True
- Réserves : functional and measurement conditions normalized; port control differs and is included in architecture cost

## VHDL_COMMON
- Propriétaire/origine : controlled adaptation of Lab B / Haroun direct VHDL
- Statut : reproduced controlled adaptation
- Ligne CSV : implementation_id = VHDL_COMMON
- Rapports : 04_CROSS_FLOW/reproductions/VHDL_timing_summary.rpt;04_CROSS_FLOW/reproductions/VHDL_utilization.rpt
- Classe : A ; comparable directement : True
- Réserves : functional and measurement conditions normalized; port control differs and is included in architecture cost

## MC_A1
- Propriétaire/origine : project A1
- Statut : archived native common-data result
- Ligne CSV : implementation_id = MC_A1
- Rapports : 03_TIMING_RESOURCES/A1_timing_summary.rpt;03_TIMING_RESOURCES/A1_utilization.rpt
- Classe : A ; comparable directement : True
- Réserves : No HLS II assigned; A2/A3 gains include algorithmic and retiming transformations, not tool-only effect

## MC_A2
- Propriétaire/origine : project A2
- Statut : archived native common-data result
- Ligne CSV : implementation_id = MC_A2
- Rapports : 03_TIMING_RESOURCES/A2_timing_summary.rpt;03_TIMING_RESOURCES/A2_utilization.rpt
- Classe : B ; comparable directement : False
- Réserves : No HLS II assigned; A2/A3 gains include algorithmic and retiming transformations, not tool-only effect

## MC_A3
- Propriétaire/origine : project A3
- Statut : archived native common-data result
- Ligne CSV : implementation_id = MC_A3
- Rapports : 03_TIMING_RESOURCES/A3_timing_summary.rpt;03_TIMING_RESOURCES/A3_utilization.rpt
- Classe : B ; comparable directement : False
- Réserves : No HLS II assigned; A2/A3 gains include algorithmic and retiming transformations, not tool-only effect

## Adaptations contrôlées

HLS reprend le FIR/LMS conventionnel des Labs A, avec l’idée de somme en arbre/unroll du candidat E2. Les produits sont restaurés en pleine précision, les arrondis/saturations sont explicites, mu vaut 1/4 et tous les échantillons mettent à jour les poids. BASE conserve les boucles séquentielles ; PARALLEL partitionne/déroule les taps et demande II=2. Les quatre entrées passées sont mémorisées explicitement : la co-simulation vérifie cette récurrence.
VHDL utilise la variante directe d’Haroun déjà présente dans synthesis/A1/rtl/a1_lms.vhd comme adaptation au contrat du projet. Ce n’est pas une simple resynthèse inchangée des 12 fichiers B3 : formats, mu, conversions et ce sont normalisés. L’origine Lab B 8/16 bits, mu=0,125, reste dans origins/. Aucune approbation personnelle nouvelle n’est attribuée à un membre.
La colonne throughput_at_target_mechs indique une capacité nominale/calculée, non un débit mesuré sur carte. Pour MC/VHDL, aucun II HLS n’est inventé : le facteur 2 correspond au clock-enable. La classe A signifie même fonction et conditions de mesure ; les architectures et protocoles ne sont pas identiques. BASE est B pour son intervalle de 55 cycles incompatible avec Ts=50 ns. A2/A3 sont B car leur algorithme est transformé.


## Reproduction depuis un dossier propre

1. MATLAB R2021b, dossier courant à la racine des preuves : `addpath('02_MATLAB_VALIDATION'); cross_flow_prepare_vectors; cross_flow_analysis;`. Le premier script crée `04_CROSS_FLOW/reproductions/code/vectors.txt` depuis les colonnes déjà remises. Le second recalcule les différences entières sur les traces effectives et génère les figures. Aucune donnée officielle supplémentaire n’est nécessaire.
2. Dans un environnement Vitis HLS 2022.2 Windows AMD64 : `vitis_hls.bat -f 04_CROSS_FLOW/reproductions/code/run_hls_common.tcl`. BASE et PARALLEL sont créés dans `%TEMP%/GEI1064_CROSS_HLS` ; simulation C, synthèse et co-simulation VHDL xsim sont rejouées. Les sources HLS sont contrôlées et adaptées ; leur validation commune ne remplace pas les archives historiques.
3. Synthèse commune Vivado 2022.2.2 : `vivado.bat -mode batch -source 04_CROSS_FLOW/reproductions/code/run_common_synthesis.tcl -tclargs VHDL <dossier_code_VHDL> <dossier_sortie>`. Pour HLS, remplacer le premier argument par HLS_BASE ou HLS_PARALLEL et donner le dossier VHDL généré par HLS. La cible, les phases d’entrée/sortie et les délais externes nuls sont définis dans le script ; les sorties incluent ressources, STA, chemins et recherche de période.
4. Le banc `a1_lms_tb.vhd` vérifie le RTL. Le banc `a1_netlist_tb.vhd` simule la netlist fonctionnelle VHDL générée par `write_vhdl` et exporte les observations signées. Le lancement se fait depuis `reproductions/code/VHDL` avec `./run_vhdl_netlist.ps1 -Netlist <sortie>/VHDL_funcsim.vhd -Vectors ../vectors.txt -WorkDirectory <dossier_simulation>`. XSim a vérifié 2 000 vecteurs avec zéro écart. Le CSV est identique octet pour octet. Les traces remises `cross_flow_VHDL_results.csv` proviennent de cette netlist, et les deux traces HLS des sorties effectives de co-simulation RTL. Les journaux PASS sont conservés dans reproductions/.

Les workspaces HLS, fichiers DCP et caches restent locaux et ne sont pas requis dans le dossier de preuves. La comparaison porte sur les résultats post-synthèse à routage estimé. Aucune implantation routée ni mesure de puissance ou sur carte n’a été exécutée pour ces nouvelles variantes.
