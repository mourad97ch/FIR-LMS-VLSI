# Mourad — Guide complet A0 et transmission de la référence

**Projet :** [FIR-LMS-VLSI](https://github.com/mourad97ch/FIR-LMS-VLSI).  
**Responsable A0 :** Mourad. **Repreneur :** Haroun.  
**Source des exigences :** énoncé GEI1064, sections 1–3, 11–18 et annexes A–C.

Ce guide distingue les preuves A0 déjà disponibles des actions personnelles et collectives qui restent à effectuer. Une case cochée ci-dessous décrit un résultat présent dans les fichiers ; elle ne certifie pas une vérification humaine par un coéquipier.

## A — Comprendre ta mission

Tu fournis le FIR fixe de référence : modèle, référence MATLAB, comparaison numérique, latence, ressources, chemin critique et conditions de reproduction. Tu transmets une version identifiée à Haroun. Tu participes ensuite aux recherches, aux propositions indépendantes et aux vérifications croisées ; la finalisation générale n'est pas ta seule responsabilité.

La progression de l'équipe est : **Mourad A0 → Haroun A1 → Aziz A2 → Hatem A3 et finalisation**.

## B — Identifier la référence disponible

La référence A0 avec son rapport est contenue dans le commit `bd467af` du dépôt. Conserver cet identifiant comme point de départ ; les guides peuvent être ajoutés dans des commits ultérieurs.

| Preuve enregistrée | Valeur A0 |
|---|---|
| Jeu vérifié | 2 000 échantillons du Lab A2 |
| MATLAB / Model Composer | Emax = MAE = MSE = 0 |
| Netlist fonctionnelle | 2 000 vecteurs + 64 cas limites, 0 écart |
| Ressources après synthèse | 135 LUT, 70 FF, 5 DSP, 0 BRAM |
| Tclk / Ts | 25 ns / 50 ns |
| WNS / WHS | +5,226 ns / +0,184 ns |
| Chemin critique | 7,239 ns ; entrée bit 15 → sortie bit 33 |
| Fmax estimée | 68,74 MHz, dans le contrat de demi-période décrit plus bas |
| Latence arithmétique ajoutée | 0 cycle |

Ces valeurs sont post-synthèse. Elles ne prouvent ni un routage physique complet ni un fonctionnement sur carte.

## C — Récupérer le dépôt proprement

Pour une nouvelle copie :

```powershell
git clone https://github.com/mourad97ch/FIR-LMS-VLSI.git
cd FIR-LMS-VLSI
git log -3 --oneline
```

Pour la copie déjà utilisée :

```powershell
git status
git switch main
git pull --ff-only
```

Sauvegarder les modifications locales avant de changer de branche. Ne pas utiliser `reset --hard` ou un push forcé pour résoudre un désaccord de fichiers.

## D — Préparer les outils

1. Utiliser MATLAB **R2021b** pour les scripts A0 fournis et leur modèle enregistré sous cette version. L'énoncé autorise aussi R2021a, mais une reprise sous R2021a exige un export compatible et une revalidation.
2. Lancer MATLAB par **Model Composer 2022.2**, pas par une session R2025a.
3. Vérifier les licences MATLAB/Simulink et Model Composer sur la machine utilisée.
4. Vérifier Vivado 2022.2 et la disponibilité de `xc7k160tfbg676-3`.
5. Adapter les chemins d'installation des lanceurs si l'autre ordinateur n'utilise pas `C:\Xilinx`.
6. Ne jamais copier de fichier `.lic` dans GitHub.

## E — Lire les fichiers dans le bon ordre

1. `README.md` : environnement et limites.
2. `model_composer/A0_FIR/parametres_A0.json` : formats et paramètres.
3. `synthesis/A0/RESULTATS_A0.txt` : contrat de validation.
4. `report/Rapport_A0_FIR_Mourad.docx` : analyse expliquée.
5. `matlab/A0/A0_FIR_reference.m` : référence indépendante.
6. `model_composer/A0_FIR/A0_FIR.slx` : modèle retenu.
7. `synthesis/A0/A0_validation_finale.json` : résultats et empreintes.

## F — Verrouiller le contrat de comparaison

Conserver N = 5, Ns = 2 000, Ts = 50 ns, Tclk = 25 ns, la cible FPGA et les outils. Les entrées et coefficients A0 sont signés Fix16,14. L'historique des entrées est initialisé à zéro.

La cible de 25 ns a été choisie pour A0 à partir des Labs A/B. Faire consigner son adoption dans le contrat commun avant de comparer A0–A3 ; ne pas prétendre que l'équipe entière l'a déjà approuvée.

## G — Préserver les données

- Entrées : `data/inputs/yn_Lab_A2_source.txt`.
- Provenance : `data/inputs/provenance_Lab_A2.json`.
- Empreinte SHA-256 attendue des entrées : `d179eb5a9c65843a8fa9920b69ed2680fbc4c0e77cb058ff28cf90662c47031a`.
- Vérifier qu'il y a 2 000 valeurs, dans le même ordre.
- Ne pas relancer un générateur aléatoire et remplacer le jeu en conservant son ancien nom.

**Point à régler pour A1 :** le fichier `inp_Lab_A2_source.txt` ne contient que 300 références désirées. Les NaN de `d_ref` au-delà de ces 300 valeurs sont explicites dans le CSV A0. Ils n'entrent pas dans les métriques du FIR fixe. Ils doivent être résolus avant une validation adaptative officielle de 2 000 points.

## H — Expliquer le calcul A0

Le calcul est `y[n] = Σ(k=0..4) w[k] × x[n−k]`, avec x[n] = 0 pour n < 0. Les cinq coefficients sont constants. La référence quantifiée utilise les valeurs réellement appliquées au modèle ; elle n'utilise pas une ancienne sortie précalculée comme solution de référence.

Les produits sont Fix32,28. La précision Full fait croître les quatre sommes jusqu'à Fix36,28. Aucun arrondi intermédiaire n'est ajouté à cette chaîne A0.

## I — Vérifier l'architecture sans l'optimiser

- Retrouver les quatre retards, les cinq produits et les quatre sommes.
- Vérifier la latence 0 des Mult et AddSub.
- Vérifier `Use behavioral HDL` sur les quatre AddSub.
- Conserver les conversions d'entrée et le format de sortie documentés.
- Ne pas ajouter de pipeline, rééquilibrer l'arbre ou déplacer des registres pour améliorer A0.

La configuration comportementale corrige la génération des additions dans cette installation. Elle ne constitue pas une nouvelle architecture optimisée à comparer aux autres.

## J — Refaire la comparaison MATLAB / Model Composer

Depuis la racine du dépôt, dans le MATLAB lancé par Model Composer :

```matlab
addpath('matlab/A0');
metrics = valider_A0_Lab_A2;
```

Le script simule le modèle, vérifie les indices temporels, régénère les CSV et les figures. Contrôler 2 000 sorties finies, aucun décalage ajusté arbitrairement et Emax = MAE = MSE = 0 pour la référence retenue.

La différence d'environ 3,007 × 10⁻⁵ avec le calcul non quantifié mesure l'effet de quantification, pas une erreur MATLAB / Model Composer.

## K — Refaire la génération et la synthèse

```matlab
addpath('synthesis/A0');
valider_et_generer_A0;
```

Le flot valide les données puis génère dans un dossier temporaire court. Il conserve localement `synthesis/A0/A0_native_synth.dcp`. Ce checkpoint est exclu de Git : il faut le régénérer sur une autre machine.

Ensuite, dans PowerShell à la racine du dépôt, avec le chemin Vivado adapté :

```powershell
& 'C:\Xilinx\Vivado\2022.2\bin\vivado.bat' -mode batch -source 'synthesis/A0/valider_timing_A0.tcl'
```

Vérifier la réussite réelle dans les rapports, pas seulement l'ouverture du programme.

## L — Comprendre le contrat temporel A0

Le banc applique les données sur front descendant et lit la sortie avant le front montant suivant. Le budget entrée–sortie est donc **12,5 ns**, avec des délais externes min/max supposés nuls.

Les exceptions natives entre registres d'historique sont conservées. Aucun faux chemin ni suppression du hold n'est utilisé. Un résultat obtenu avec des entrées sur front montant n'est pas interchangeable avec celui-ci.

## M — Contrôler le STA et les ressources

Relire :

- `A0_timing_summary.rpt` : WNS, WHS, TNS, THS et endpoints en violation ;
- `A0_check_timing.rpt` : couverture réelle des horloges et interfaces ;
- `A0_utilization.rpt` : LUT, FF, DSP et BRAM ;
- `A0_critical_paths.rpt` : source, destination, budget, délai et chaîne d'opérateurs.

Retrouver le chemin entrée bit 15 → sortie bit 33, via Produit_0 et les cellules additives regroupées sous Somme_4. Conserver le rapport brut si une nouvelle machine donne des résultats différents ; ne pas remplacer les nombres par ceux de la référence.

## N — Refaire la vérification de netlist

Dans MATLAB :

```matlab
addpath('synthesis/A0');
preparer_validation_netlist_A0;
```

Le dossier temporaire indiqué contient le banc, la netlist et les mots hexadécimaux. Depuis ce dossier, dans un environnement Vivado :

```powershell
xvlog --sv A0_netlist_tb.sv A0_corrected_funcsim.v 'C:\Xilinx\Vivado\2022.2\data\verilog\src\glbl.v'
xelab A0_netlist_tb glbl -L unisims_ver -L unimacro_ver -L secureip -s A0_netlist_check
xsim A0_netlist_check -runall
```

Adapter le chemin de `glbl.v`. Attendre `A0_NETLIST_VALIDATION_PASS`, contrôler `errors=0` et les 2 064 lignes du CSV de résultats. Cette simulation est fonctionnelle, sans annotation de délais.

## O — Présenter la latence et Fmax correctement

Les quatre retards représentent les échantillons passés. La latence arithmétique ajoutée d'A0 est 0 cycle.

Pour le chemin critique A0 sur une demi-période : `Tmin_est = 2 × (12,5 − 5,226) = 14,548 ns`, donc Fmax estimée ≈ 68,74 MHz. Ne pas utiliser `1000/(25−WNS)` ici. Ne pas appliquer automatiquement ce facteur 2 au chemin d'une autre architecture : lire son budget et sa classe de chemin.

## P — Préparer la transmission à Haroun

Transmettre le lien GitHub, le commit A0 retenu, le modèle, les scripts, les CSV, les rapports et le rapport Word. Signaler explicitement les 300 références désirées disponibles, la convention d'interface et les fichiers binaires à régénérer.

Demander à Haroun de reproduire un calcul et de retrouver les résultats bruts. La demande ne devient une vérification PASS qu'après son travail et l'enregistrement de ses observations.

## Q — Vérifier A1 lorsque Haroun la transmet

**Vérification proposée pour Mourad, non encore réalisée :**

1. Retrouver μ = 0,25 et les poids initiaux nuls, sauf exception officielle documentée.
2. Vérifier que y[n] utilise w[n−1], puis que la correction produit w[n].
3. Recalculer les différences de sortie, d'erreur et des cinq poids sur les CSV A1.
4. Retrouver les deux fenêtres de convergence de 200 échantillons.
5. Confirmer que le rapport de timing correspond au modèle et au même contrat.
6. Enregistrer valeurs originales, valeurs retrouvées, méthode, source et statut dans `team_cross_checks.csv`.

## R — Vérifier le timing final d'Hatem

**Autre vérification proposée pour Mourad :** retrouver indépendamment le pire chemin d'A3/A3_FINAL, son WNS, son budget, ses opérateurs et son rapport source. Une valeur de Fmax seule ne suffit pas.

Comparer le classement réel à celui annoncé dans le rapport. Si le budget ou la phase d'interface diffère d'A0, demander une analyse comparable ou une qualification explicite.

## S — Produire ta proposition indépendante

Avant la convergence sur la solution optimisée, dessiner une proposition distincte respectant l'algorithme cible et D1 = 5, D2 = 3. Tu peux étudier une organisation des sous-systèmes ou une stratégie de cut-set pour la suite, sans modifier A0.

Conserver auteur, date réelle, hypothèses, bénéfice attendu, coût/risque et sources. Ne pas prendre le dessin d'un autre membre et le déclarer indépendant. Les candidats sont comparés ensuite en équipe ; au moins deux, idéalement trois, sont exigés.

## T — Réaliser ta recherche autonome

Question possible : « Comment une interface sur demi-période et la croissance des additions influencent-elles une comparaison de timing FIR ? »

- Analyser au moins trois sources trouvées de manière autonome, pas seulement les références déjà fournies par le cours.
- Documenter mots-clés, site/base, critères de sélection, qualité et limites.
- Comparer explicitement au moins deux sources.
- Relier une information à une décision ou interprétation réelle : CONFIRMED, MODIFIED, REJECTED ou REFINED.
- Fournir la fiche individuelle `research_<initiales>.pdf` d'environ une page et les lignes correspondantes des CSV de recherche.

Ces sources restent à rechercher et à lire ; ce guide ne constitue pas une preuve de recherche effectuée.

## U — Contribuer aux obligations collectives

Fournir tes hypothèses d'effort A0, de validation et de documentation pour le NRE. Participer à R1 avant la finalisation, puis expliquer les révisions réelles pour R2. Les estimations doivent être identifiées comme telles.

Fournir aussi les limites d'A0, le défaut de couverture du STA rencontré et sa correction/revalidation pour le registre de défauts et la provenance. Hatem consolide ; il ne doit pas inventer tes heures ou tes vérifications.

## V — Garder des commits simples et une version identifiable

Exemples de messages : `Mettre à jour A0`, `Ajouter la vérification A1`.

```powershell
git status
git add <fichiers-vérifiés>
git commit -m "Mettre à jour A0"
git push
git rev-parse HEAD
```

Remplacer `<fichiers-vérifiés>` par les chemins réels. Contrôler la liste avant publication. Ne pas pousser licences, SDK, caches ou identifiants.

## W — Distinguer travail et remise finale

Le dépôt utilise `model_composer/`, `matlab/`, `data/`, `synthesis/` et `report/`. Le ZIP final utilise les dossiers imposés par la section 18.

Pour A0 : `00_MODELS/A0_FIR.slx`, les deux CSV dans `01_CSV/`, la référence dans `02_MATLAB_VALIDATION/`, les deux rapports dans `03_TIMING_RESOURCES/`.

L'archive locale `A0_validation_finale.zip` est un lot de travail A0, pas le ZIP final complet de l'équipe. Hatem doit réassembler la remise selon la section 18 ; les données officielles sources et les workspaces complets n'y sont pas dupliqués par défaut.

## X — Rédiger et défendre ta contribution

Savoir expliquer le FIR, les formats, l'effet de quantification, la différence entre mémoire et latence, le chemin critique, les 5 DSP, le contrat de demi-période et les limites du PASS post-synthèse.

Rattacher chaque chiffre à un CSV ou rapport. Conserver les légendes sous les figures et tableaux et les sources de capture. Ne pas annoncer les résultats A1–A3 avant leur mesure.

## Y — Critères de clôture de ta partie

- [x] Preuves A0 numériques et post-synthèse présentes.
- [x] Rapport Word A0 présent dans `report/`.
- [x] Dépôt public et sources A0 accessibles.
- [ ] Reprise A0 réellement vérifiée par Haroun et consignée.
- [ ] Contrat commun adopté et tracé par l'équipe.
- [ ] Recherche individuelle et proposition indépendante documentées.
- [ ] Vérifications A1 et timing final réalisées au moment approprié.

## Z — Message de transmission à compléter avec des faits

Transmettre : architecture, commit, modèle, jeu de données, formats, Ts/Tclk, phase d'interface, erreurs numériques, ressources, timing, limites et nom du vérificateur réel. Identifier les actions restantes, notamment d[n] complet pour A1. Ne jamais remplacer une vérification manquante par une déclaration collective supposée.
