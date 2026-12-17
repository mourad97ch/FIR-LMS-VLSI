LABORATOIRE B3 — FIR–LMS
Mourad Chrami — CHRM15269700 — GEI1064

CONTENU DE LA REMISE
RAPPORT : rapport Word final. Ajouter son export PDF avant la remise définitive.
RTL : 12 sources VHDL issues de B2 ; attribut use_dsp dans mult_rtl.
CONSTRAINTS : contrainte clk de 10 ns.
TB : testbench après implémentation, 200 vecteurs.
DATA : entrées et référence MATLAB du B2, conservées sans régénération.
MATLAB : script du professeur et fonctions de conversion fournies.
REPORTS : ressources, timing, routage, DRC et rapports HLS A3 utilisés.
RESULTS : sorties, journaux, captures de la séance et comparaisons MATLAB.
SCRIPTS : reconstruction du projet et correction des constantes.

RECONSTRUIRE LE PROJET
Utiliser Vivado 2022.2.2 avec la cible xc7k160tffv676-1.
Dans Vivado, utiliser Tools > Run Tcl Script et sélectionner SCRIPTS/recreer_projet_B3.tcl.
Ce script retrouve les fichiers depuis son propre dossier, crée VIVADO_REPRODUCTION, lance la synthèse et le routage, puis laisse le design ouvert. Le dossier complet peut être déplacé ; aucun chemin personnel n'est requis.
Si le projet de reconstruction existe déjà, le script s'arrête pour éviter de l'écraser.
Les nouveaux rapports sont enregistrés dans REPORTS_REPRODUCTION ; les rapports de référence restent dans REPORTS.

CORRECTION ET LIMITES
Le script reparer_constantes.tcl s'exécute avant opt_design. Il remplace 32 pilotes VCC mal reconnus par des LUT1 inverseuses alimentées par GND. Les mesures finales incluent ce coût ; le calcul VHDL reste inchangé.
Le rapport automatique de puissance est désactivé, car il provoquait un plantage de Vivado. Aucune puissance n'est annoncée.
Le routage est complet sans erreur. Les avertissements de broches, de normes électriques et de configuration ne sont pas masqués. Aucun bitstream de carte n'est remis.

REPRODUIRE LES SIMULATIONS
Top de simulation : fir_lms_post_tb. Les trois fichiers DATA doivent être présents dans le dossier de travail du simulateur ; Vivado les ajoute comme fichiers de simulation. Le générique DATA_DIR peut aussi désigner DATA.
T_CLK_NS est actuellement à 100 par défaut. Utiliser 10 pour Functional et Timing 10 ns, puis 100 pour Timing 100 ns. Adapter seulement ce générique et relancer l'élaboration de la simulation. La contrainte XDC reste à 10 ns.
Lancer Post-Implementation Functional, puis Post-Implementation Timing, et exécuter Run All. Préserver le fichier out_x_est_OUT_VIVADO.txt après chaque essai sous un nom distinct.
Attendus sur 200 sorties : Functional 10 ns = 0 écart ; Timing 10 ns = 197 écarts ; Timing 100 ns = 0 écart.
Les sorties conservées dans RESULTS correspondent à ces essais. Le compteur nombre_ecarts et le journal donnent le résultat aux instants d'acquisition valides.

COMPARAISON MATLAB
Utiliser uniquement la partie 2 de MATLAB/fir_lms.m avec les fonctions fournies ; ne pas relancer la génération de données.
Depuis MATLAB, sélectionner RESULTS/out_B3_Timing_10ns.txt ou RESULTS/out_B3_Timing_100ns.txt comme sortie Vivado, et DATA/out_x_est_OUT_MATLAB.txt comme référence.
Les fichiers FIG et PNG conservés dans RESULTS/MATLAB montrent les deux comparaisons. À 10 ns : erreur maximale 1,31170654296875 et RMSE 0,602734557441176. À 100 ns : erreurs nulles.

MESURES FINALES
294 LUT, 108 registres, 11 DSP, 0 BRAM.
Chemin critique 21,572 ns ; WNS -11,596 ns ; TNS -857,714 ns.
Le calcul est validé sur les 200 vecteurs à 100 ns ; l'objectif de 10 ns n'est pas satisfait.
Les résultats HLS A3 utilisent int 32 bits et des estimations avant routage ; la comparaison avec le RTL fixe 8/16 bits doit conserver cette réserve.
