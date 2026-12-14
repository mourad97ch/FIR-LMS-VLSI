# GEI1064 — A2, relaxed look-ahead D1 = 5 et D2 = 3

## Base de travail

### Complement : validation native Model Composer executee

Le modele `model_composer/A2_RLA/A2_RLA_D1_5_D2_3.slx` est maintenant
genere et simule sous MATLAB R2021b Update 8 / Model Composer 2022.2.
Sur les 2000 couples communs, Emax_y = MAE_y = MSE_y = Emax_e = MSE_e = 0,
les cinq E_wk,max = 0 et E_w,max = 0. Une reference entiere independante
(`synthesis/A2/preparer_validation_MC.py`) reproduit les memes trajectoires.
La netlist native post-synthese passe 2000 comparaisons y/e/cinq poids
sans ecart (`A2_MC_NETLIST_PASS_REFERENCE`). Le modele conserve les
equations documentees ci-dessous, les conversions et les etats initiaux.

| Mesure native Model Composer | Resultat |
|---|---:|
| LUT / FF / DSP / BRAM | 853 / 1216 / 16 / 0 |
| Tclk / Ts | 25 ns / 50 ns |
| WNS / WHS | +2,030 ns / +0,184 ns |
| TNS / THS | 0 ns / 0 ns |
| Chemin critique | 10,435 ns |
| Debut / fin | gw_x[15] / gw_out_e[14] |
| MSE debut / fin de l'erreur LMS | 0,035530008 / 0,00012577945 |
| Gain de convergence G_e | 24,509856 dB |

Le STA conserve le meme contrat que le flot MC A1 : entrees au front
descendant, sorties capturees au front montant suivant, delais externes
nuls et budget de 12,5 ns. Les controles no_clock, no_input_delay,
no_output_delay, unconstrained_internal_endpoints et loops valent zero.
Il s'agit de timing post-synthese, avec routage estime, sans fermeture
physique apres routage ni essai sur carte. Le port d'horloge OOC ne porte
pas HD.CLK_SRC : le delai d'horloge d'une integration physique n'est pas
valide ici. Les noms de wrapper DUT_A1_bd proviennent du Hub A1 clone ;
le circuit interne genere est a2_rla_dut et sa netlist a ete comparee.

Ces preuves completent les essais VHDL directs historiques ci-dessous,
qui restent inchanges. Le WNS negatif du VHDL direct n'est pas celui du
modele MC natif. Pour comparer A1 et A2 dans le meme flot MC, utiliser
les dossiers MC_regenerated des deux architectures. Une revue humaine
de l'equipe et l'equivalence avec le futur A3 restent a realiser.

Les scripts de validation, de generation, de STA, de simulation netlist
et de consolidation accompagnent les preuves. Les graphiques et leurs
FIG editables sont dans `synthesis/A2/MC_regenerated/`. Cette validation
executee avec l'assistance de Codex ne remplace pas une attestation de
verification croisee personnelle d'un membre.

A1 de Haroun, commit `afe2be9824207ce77e2e2171bd43b70852fc7268`. Le jeu commun de cette version contient 2 000 couples finis et provient de la méthode du Lab A2 régénérée avec la graine 1064. Empreinte SHA-256 du CSV vérifiée : `cb3967797de584b88a32d930a547c530d8029124ba48bb6ad87854955f1aaa43`. Échantillonnage de 50 ns, horloge de 25 ns, cible xc7k160tfbg676-3.

## Dérivation et dépendances

Les indices commencent à n = 0. X(n) contient x(n) à x(n−4). A1 calcule la sortie avec W(n−1), puis applique W(n) = W(n−1) + μe(n)X(n). En développant trois mises à jour en arithmétique idéale, on obtient W(n−3) + μ[g(n) + g(n−1) + g(n−2)], où g(j) = e(j)X(j). En précision finie, ce développement omet les conversions intermédiaires de la récurrence A1.

La relaxation décale les trois gradients de cinq échantillons et utilise le poids W(n−3) dans le FIR. Les trois termes sont conservés (LA = D2 = 3) pour garder le gain de correction nominal avec μ = 0,25. La relaxation suppose que le retard des gradients et des coefficients reste compatible avec la dynamique d'adaptation. La mesure sur le jeu commun vérifie ce comportement pour ce jeu uniquement. Forme d'après les équations (7) à (11) et (29). [Shanbhag–Parhi, 1993](https://shanbhag.ece.illinois.edu/publications/naresh-tcas1993.pdf) · [Shanbhag, 1998](https://shanbhag.ece.illinois.edu/publications/shanbhag-ijwin1998.pdf)

~~~text
A1 : W(n) ─ z⁻¹ ─ W(n−1) ─ FIR ─ erreur ─ gradient ─ ajout/Q ─ W(n)
                    └───────────────────────────────────┘

A2 : W(n) ─ z⁻³ ─ W(n−3) ─ FIR ─ erreur ─ gradient ─ z⁻⁵ ─┐
                    │                               z⁻⁶ ─┼─ somme ─ ajout/Q ─ W(n)
                    │                               z⁻⁷ ─┘            │
                    └─────────────────────────────────────────────────┘
~~~

Équations implantées. Q est la conversion en Fix16,14, arrondi au plus proche, égalités loin de zéro et saturation.

~~~text
y(n) = W(n−3)ᵀ X(n)
e(n) = Q(d(n) − Q(y(n)))
g(n) = e(n) X(n)
W(n) = Q(W(n−3) + [g(n−5) + g(n−6) + g(n−7)] / 4)
~~~

Soient F le délai FIR + erreur quantifiée, G le délai de gradient et du facteur μ, S le délai des deux additions de gradients et U le délai addition/quantification des poids. En unités ns par échantillon, A1 a les moyennes de boucle U/1 et (F+G+U)/1. A2 a les moyennes U/3 et (F+G+S+U)/8, /9 et /10. Il en résulte T∞,A1 = F+G+U et T∞,A2 = max(U/3, (F+G+S+U)/8). En prenant seulement comme exemple normalisé F=6 (un produit, quatre sommes, une soustraction), G=1 (produit, μ réalisé par changement d'échelle), S=2, U=1, et en négligeant Q, on obtient 8τ et 1,25τ. Ce calcul exprime la borne pour des opérateurs de délai uniforme τ. Le chemin Vivado inclut les conversions, le placement estimé et les exigences d'interface.

## États, disponibilité et correspondance

Tous les états retardés sont nuls avant n=0. Les états RTL avancent aux fronts montants où CE=1, un front sur deux. Les sorties sont combinatoires pendant l'échantillon. Le banc les lit au front de capture, avant l'avancement des états. La correspondance RTL observée est L_A2 = 0 échantillon de décalage des indices, avec un demi-cycle de phase entrée-sortie. L'impulsion force la première correction des poids à n=5, puis la même correction aux deux phases suivantes. Ce délai d'adaptation est distinct de la latence de sortie.

| État ou terme | MATLAB | RTL | Bloc du générateur Model Composer | Format et séquence |
|---|---|---|---|---|
| X(n) | history | taps | GW_x, retard_x1…retard_x4 | Fix16,14. Quatre retards unitaires |
| W(n−3) | old | state_w(3) | Mise_a_jour_LMS/etat_w0…4 | Fix16,14. Trois retards, écriture de W(n) |
| y(n) | rawY | fir/acc | FIR | Fix36,28. Produits Fix32,28 |
| e(n) | E | error_q | Q_y, soustraction_d_y, Q_e | Fix16,14. Q avant la soustraction et après |
| X(n−1), e(n−1) | G reçoit le produit à l'indice logique n | taps_age1, error_age1 | D1_x*_age1, D1_erreur_age1 | Un registre Fix16,14 sur chaque terme |
| g(n−4), g(n−5), g(n−6) | G | gradient(4 à 6) | g*_age4…6 | RTL Fix32,28. En MC μ est inclus en pleine précision |
| g(n−5)+g(n−6)+g(n−7) | sum(G(...)) | sum_age5 | somme_g*_12, somme_g*_123, D1_somme_g* | RTL Fix34,28. Écrit à partir des trois âges précédents |
| W(n) | updated | next_w | addition_w*, Q_w* | Fix16,14. Une seule conversion après la somme complète |

## Simulation et convergence

Vivado Simulator 2022.2 compare MATLAB au VHDL puis à la netlist fonctionnelle post-synthèse. Sur chacune des deux simulations, 2 000 vecteurs communs, 16 d'impulsion et 64 de bornes correspondent exactement. Emax_y, MAE_y, MSE_y, Emax_e, MSE_e, les cinq E_wk,max et E_w,max valent zéro. Les deux CSV `*_samples.csv` contiennent les entiers observés. Pour décoder la sortie, diviser y_int par 2^28 et les autres signaux par 2^14.

| Mesure | A1 MATLAB | A2 MATLAB |
|---|---:|---:|
| MSE de l'erreur, points 1–200 | 0,031266345 | 0,035530008 |
| MSE de l'erreur, points 1801–2000 | 0,000128343 | 0,000125779 |
| G_e (dB) | 23,867 | 24,510 |

L'erreur quadratique moyenne initiale augmente de 13,64 %. La moyenne de fin baisse de 2,00 %. L'écart de poids finaux L2 vaut 0,002374887. Les poids A2 finaux sont [1,6708374, −0,0806885, 0,3864746, −0,0895386, 0,0531006]. L'augmentation de G_e dépend aussi de la hausse de l'erreur initiale. Voir le [tracé de convergence](../../synthesis/A2/A2_convergence.png) et les [données de convergence](../../synthesis/A2/A2_convergence.json).

## Timing et ressources Vivado

Comparaison des variantes VHDL directes, post-synthèse avec délais estimés et mêmes contraintes. Données d'entrée au front descendant, capture au front montant suivant, délais externes nuls. Le chemin entre ports dispose de Tclk/2. La projection de fréquence à incertitude constante utilise T_min = 25 ns − 2 × WNS pour le chemin critique à demi-cycle. Les chemins registre-registre ont une marge positive à 25 ns dans les deux rapports.

| Mesure | A1 RTL | A2 RTL |
|---|---:|---:|
| LUT | 867 | 992 |
| FF | 32 | 890 |
| DSP | 10 | 10 |
| BRAM | 0 | 0 |
| Délai du pire chemin | 21,571 ns | 14,900 ns |
| WNS | −9,106 ns | −2,436 ns |
| WHS | +0,082 ns | +0,071 ns |
| Délai du pire chemin registre-registre par slack | 19,336 ns | 12,666 ns |
| Fréquence estimée, interface comprise | 23,14 MHz | 33,48 MHz |

Le pire chemin passe de x[15] → w0_next[0] (FIR, erreur et mise à jour, 56 niveaux) à x[15] → e[0] (FIR et erreur, 33 niveaux). Le délai se réduit de 30,93 % et la fréquence projetée augmente de 44,66 %. Le coût est de 125 LUT supplémentaires (+14,42 %) et de 858 FF (+2 681,25 %), surtout pour les historiques de gradients et de poids. Les DSP et la latence en échantillons restent identiques. A2 améliore le débit projeté, tout en échouant encore au setup de l'interface à 40 MHz. [Rapport de timing](../../synthesis/A2/A2_VHDL_timing_summary.rpt) · [Pires chemins](../../synthesis/A2/A2_VHDL_critical_paths.rpt)

## Reproduction et transmission

1. MATLAB, depuis la racine du dépôt. Exécuter `addpath('matlab/A2'); valider_A2_reference`.
2. Vivado 2022.2. Exécuter `vivado -mode batch -source synthesis/A2/build_A2_vivado.tcl`.
3. PowerShell. Exécuter `./synthesis/A2/run_A2_xsim.ps1`, puis la même commande avec `-Netlist`.
4. Model Composer 2022.2 avec MATLAB R2021b. Exécuter `creer_A2_ModelComposer`, puis `valider_A2_ModelComposer` et générer les rapports natifs. Le générateur clone A1 et conserve son contrat de simulation. Il faut vérifier le diagramme, les traces et la génération HDL dans cet environnement. Le poste de préparation dispose uniquement de MATLAB R2026b et les preuves ci-dessus proviennent du flot RTL direct.
5. Pour la revue d'Hatem, reproduire le tableau de convergence, contrôler les lignes n=5 à 7 de l'impulsion et retrouver le pire chemin à partir du rapport. L'équivalence A2–A3 et la revue humaine attendent les contributions de l'équipe.

## Provenance et contribution individuelle

Le modèle A1, ses sources et le dataset proviennent de Haroun. La fonction d'arrondi RTL et le gabarit de contraintes sont repris de son flot VHDL. Les équations et hypothèses s'appuient sur les sources citées. Code A2, scripts, analyse et brouillon de recherche préparés avec l'assistance de Codex, le 13 décembre 2026. Les tests exécutés sont détaillés ci-dessus. La lecture du manuel et des notes de cours, la proposition indépendante datée d'Aziz et sa validation des sources restent à consigner personnellement.
