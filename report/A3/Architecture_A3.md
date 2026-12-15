# A3 — retiming de l'architecture RLA A2

## Base et perimetre

Base A2 validee : commit `fb5e19641e95cb82cca564c8e2bfd17a2b565646`.
Modele : `model_composer/A3_Retiming/A3_RLA_Retimed.slx`.
Le travail A3 reste local, sans publication GitHub, a la demande de Mourad.

N=5, D1=5, D2=3, mu=0,25, FPGA xc7k160tfbg676-3, Tclk=25 ns et
Ts=50 ns sont conserves. Le jeu commun regenere de Haroun contient
2000 couples finis, SHA-256 du CSV :
`cb3967797de584b88a32d930a547c530d8029124ba48bb6ad87854955f1aaa43`.
Les conversions, arrondis et saturations d'A2 sont inchanges. Les retards
des produits conservent leur pleine precision Fix32,28 ; la sortie reste
Fix36,28 et les entrees, erreurs et poids restent Fix16,14.

## Transformation et legalite

A2 porte le registre `D1_erreur_age1` apres le calcul de l'erreur.
A3 retire ce registre et le repartit sur les cinq sorties de produits
du FIR (`RT_produit0` a `RT_produit4`) et sur d (`RT_reference_d`).
Le chemin combinatoire produits-sommes-conversions-erreur est ainsi
coupe entre les produits et les sommes. L'erreur qui alimente mu_e est
toujours e(n-1), alignee avec les cinq x(n-1) deja retardes dans le LMS.
Les etats de poids de profondeur trois et les autres historiques des
gradients sont conserves. Aucun calcul de somme n'est reassocie et aucune
conversion n'est deplacee par rapport aux operations arithmetiques.

La convention utilisee est w_r(u,v)=w(u,v)+r(v)-r(u).
On prend r=1 sur les quatre sommes FIR, Q_y, la soustraction et Q_e ;
r=0 sur les autres noeuds. La table `retiming_edges.csv` verifie les
aretes modifiees et les aretes de fermeture : aucun w_r negatif.
Les aretes restantes ont la meme valeur de r aux deux extremites.
Les sommes des retards sur les boucles sont conservees par telescopage.

Pour les ports d'observation, la reference de comparaison est A2 avec
une latence de frontiere d'un echantillon sur y, e et les cinq poids.
Les retards y/e sont absorbes par le retiming du FIR et de l'erreur.
Les cinq `RT_observation_w*` restent uniquement sur les sorties de poids,
jamais dans la boucle adaptative. Ces registres d'observation ne doivent
pas etre confondus avec les etats qui servent au calcul de W(n).
Tous les nouveaux registres sont initialises a zero, ce qui correspond
aux produits et erreurs nuls avant n=0. La simulation controle aussi
explicitement les sept sorties initiales nulles.

## Alignement et equivalence

Le retard externe derive du graphe est exactement un echantillon,
soit deux cycles de base (50 ns). Il n'est pas choisi par recherche de
correlation. La simulation contient 2001 instants : 2000 entrees communes
puis une entree nulle de vidage, qui ne fait pas partie du dataset.
On compare les 2000 sorties A3 aux instants 50 ns a 100 us aux indices
logiques 0 a 1999 d'A2. Aucun dernier echantillon n'est elimine.

Deux controles sont executes sous MATLAB R2021b / Model Composer 2022.2 :

1. Reference MATLAB A2 contre le modele A3 aligne.
2. Modele A2 reellement rejoue contre le modele A3 aligne.

Pour chacun, Emax_y=MAE_y=MSE_y=Emax_e=MSE_e=Ew_max=0 ; les cinq
trajectoires des poids correspondent exactement. La reference entiere
independante confirme les 2000 y/e et poids. La netlist native A3 compare
2001 observations, dont une initiale nulle, et restitue 2000 paires utiles
sans ecart. Son marqueur de reussite est `A3_MC_NETLIST_PASS_REFERENCE`.

La convergence reste celle d'A2 : MSE debut 0,035530007965862753,
MSE fin 0,00012577945366501808, G_e=24,5098560086122 dB.
Le retiming change l'instant de disponibilite, pas l'algorithme adaptatif.

## Mesures natives apres synthese

| Mesure | A2 MC | A3 MC |
|---|---:|---:|
| LUT | 853 | 860 |
| FF | 1216 | 1456 |
| DSP / BRAM | 16 / 0 | 16 / 0 |
| WNS a 25 ns | +2,030 ns | +9,609 ns |
| WHS | +0,184 ns | +0,184 ns |
| TNS / THS | 0 / 0 ns | 0 / 0 ns |
| Delai du chemin de plus faible slack a 25 ns | 10,435 ns | 3,334 ns |
| Delai du chemin registre-registre de plus faible slack | 10,156 ns | 14,239 ns |
| Retard externe d'observation | 0 echantillon | 1 echantillon |
| Periode minimale projetee apres synthese | 20,940 ns | 14,386 ns |
| Frequence maximale projetee apres synthese | 47,755 MHz | 69,512 MHz |

Le compromis est explicite : +7 LUT et +240 FF pour une marge setup
accrue, au prix d'un echantillon de latence. Le nombre de DSP est conserve.
Le debit effectivement simule reste 20 Mechantillons/s, car Ts=50 ns.

Le chemin de plus faible slack A3 va de gw_x[15] a RT_produit0, avec un
budget de 12,5 ns. Il ne contient plus que le produit DSP. Le chemin
interne depuis RT_produit0 vers g0_age4 contient cependant 14,239 ns
de donnees et dispose d'un cycle entier. Ainsi, 3,334 ns ne represente
pas la plus longue chaine combinatoire d'A3 et ne suffit pas a calculer
sa frequence limite. Le calcul 1/3,334 ns serait trompeur.

La projection separe les chemins depuis les entrees (demi-cycle) et
depuis les registres (cycle entier), sans exception de timing. A2 reste
limitee par les entrees, A3 par le chemin interne registre-registre.
Le script `projeter_frequence.tcl` confirme la projection en recreant
l'horloge sur les checkpoints existants : a Tmin+0,001 ns, WNS=+0,001 ns
et WHS=+0,184 ns dans les deux cas. Aucun placement-routage n'est relance.
Le gain de frequence projetee est d'environ 45,6 %, pour +0,82 % de LUT,
+19,74 % de FF et un echantillon de latence en plus. Ce resultat reste
une projection avec les delais OOC estimes et ne change pas Ts=50 ns
dans les modeles livres. Les rapports cibles a 25 ns restent inchanges.

Le contrat externe reste entrees au front descendant, sorties capturees
au front montant suivant, delais externes supposes nuls. A3 n'a plus de
chemin combinatoire direct entree-sortie ; le STA verifie separement
entree-registre, registre-registre et registre-sortie. Les controles de
couverture no_clock, no_input_delay, no_output_delay, boucles et extremites
internes non contraintes sont tous nuls. Aucune exception de timing n'est
ajoutee. Les delais de routage et d'horloge OOC sont estimes ; aucune
fermeture physique apres routage ni validation sur carte n'est revendiquee.

## Reproduction et preuves

`matlab/A3/Valider_A3_Model_Composer.bat` rejoue A2 et A3, exporte les
CSV alignes, les donnees brutes, les metriques et les graphiques.
`matlab/A3/Generer_A3_Model_Composer.bat` genere le HDL et la synthese
sur une copie temporaire, sans ecraser le modele livre.
`valider_timing_A3_MC.tcl` analyse le checkpoint natif, cree les rapports
et exporte la netlist. `preparer_validation_MC.py` prepare les vecteurs
independants ; `run_MC_netlist.ps1` execute la comparaison XSIM ;
`finaliser_MC_results.py` verifie les marqueurs, les 2000 lignes et les
rapports avant de calculer les empreintes des preuves.

Les preuves sont dans `synthesis/A3/MC_regenerated/` : CSV signaux/poids,
CSV brut avec remplissage, diagrammes, table de retiming, metriques,
rapports de ressources et de timing et journal de netlist. Les checkpoints,
la netlist generee et les caches restent locaux et sont regenerables.
Les noms de wrapper DUT_A1_bd sont herites du Hub clone ; le coeur est
`a3_rla_dut` et sa fonction est verifiee par la netlist.

Ce travail est realise avec l'assistance de Codex. Il ne constitue pas
une verification croisee personnelle effectuee par Aziz ou Hatem.
La recherche autonome et les attestations humaines restent a fournir.
L'etude P0/P1/P2, la comparaison entre outils et la remise collective ne
font pas partie de cette validation A3 de precision inchangee.
