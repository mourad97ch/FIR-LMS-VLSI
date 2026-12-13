# Haroun — Guide complet A1, FIR–LMS conventionnel

**Projet :** [FIR-LMS-VLSI](https://github.com/mourad97ch/FIR-LMS-VLSI).  
**Compte :** `harounazzabi`. **Tu reçois :** A0 de Mourad. **Tu transmets :** A1 à Aziz.  
**Source :** énoncé GEI1064, sections 1, 2, 4, 11–18 et annexes A–C.

Ce fichier est une procédure de travail. A1 n'est pas déclarée réalisée ou validée par la présence de ce guide.

## A — Comprendre ton résultat attendu

Construire le LMS conventionnel, sa référence MATLAB indépendante et les preuves de sortie, erreur, poids, convergence, latence, ressources et timing. A1 devient la référence adaptative qu'Aziz transformera en A2.

Ton travail ne consiste pas à recopier les anciennes sorties du Lab B2 ni à insérer des registres arbitrairement dans la boucle pour obtenir un meilleur WNS.

## B — Accéder au projet

Accepter l'invitation GitHub en écriture si nécessaire. Pour une nouvelle copie :

```powershell
git clone https://github.com/mourad97ch/FIR-LMS-VLSI.git
cd FIR-LMS-VLSI
git switch -c A1-LMS
```

Si tu possèdes déjà une copie propre : mettre `main` à jour avec `git pull --ff-only`, puis créer ta branche. Les droits d'écriture permettent la reprise ; les branches limitent les collisions, sans imposer une nouvelle règle d'approbation GitHub.

## C — Reprendre les bonnes sources A0

Lire `README.md`, `synthesis/A0/RESULTATS_A0.txt`, `model_composer/A0_FIR/parametres_A0.json` et le rapport Word. La version A0 avec rapport est identifiée par le commit `bd467af`.

Fichiers de départ :

- `model_composer/A0_FIR/A0_FIR.slx` ;
- `matlab/A0/A0_FIR_reference.m` ;
- `data/inputs/yn_Lab_A2_source.txt` ;
- `data/csv/A0_FIR_signals.csv` et `A0_FIR_coefficients.csv` ;
- rapports et contraintes sous `synthesis/A0/`.

Les checkpoints et IP générées ne sont pas dans Git ; les scripts les régénèrent avec les outils sous licence.

## D — Effectuer ta première vérification croisée

**Vérification proposée, à réaliser réellement avant de la déclarer :**

1. Recalculer quelques sorties A0 avec la référence puis la comparaison complète.
2. Retrouver les 2 000 lignes et l'absence d'écart.
3. Lire 135 LUT, 70 FF, 5 DSP et 0 BRAM dans le rapport brut.
4. Lire WNS +5,226 ns, WHS +0,184 ns et la convention d'interface.
5. Identifier le chemin entrée bit 15 → sortie bit 33.
6. Consigner sources, méthode, valeurs retrouvées et statut dans `team_cross_checks.csv`.

Une lecture de rapport et une nouvelle simulation sont deux méthodes différentes : indiquer exactement celle utilisée.

## E — Préparer l'environnement A1

Utiliser Model Composer 2022.2, Vivado 2022.2 et, pour la reprise directe des fichiers fournis, MATLAB R2021b. La cible est `xc7k160tfbg676-3`, pas la ZedBoard des anciens travaux B.

Créer une copie du modèle, sans remplacer A0. Dossiers de travail conseillés :

```text
model_composer/A1_LMS/A1_LMS.slx
matlab/A1/A1_LMS_reference.m
data/csv/A1_LMS_signals.csv
data/csv/A1_LMS_weights.csv
synthesis/A1/
figures/A1/
```

Ce sont des emplacements de travail ; les noms finaux imposés sont rappelés plus bas.

## F — Régler la référence désirée avant l'essai officiel

L'entrée x[n] possède 2 000 valeurs, mais `inp_Lab_A2_source.txt` n'en contient que 300 pour d[n]. Le CSV A0 affiche donc des NaN dans `d_ref` après cette portion.

1. Retrouver le signal désiré complet dans les ressources officielles ou le régénérer selon leur méthode confirmée, avec la bonne séquence et sa provenance.
2. Vérifier 2 000 valeurs finies et l'alignement x[n]/d[n].
3. Conserver le fichier, ses paramètres de génération et son empreinte.
4. Faire mettre à jour la provenance commune.

**Ne pas** remplacer les NaN par zéro, répéter 300 valeurs, interpoler ou changer le tirage pour déclarer une validation officielle. En attendant, tu peux construire et tester A1 sur un jeu didactique clairement identifié, sans le présenter comme l'expérience officielle.

## G — Écrire le contrat mathématique A1

L'énoncé impose :

```text
xvec[n] = [x[n], x[n−1], ..., x[n−4]]ᵀ
y[n]    = w[n−1]ᵀ xvec[n]
e[n]    = d[n] − y[n]
w[n]    = w[n−1] + μ e[n] xvec[n]
μ       = 0,25
```

Les poids initiaux sont nuls, sauf indication officielle explicite contraire. Les coefficients fixes d'A0 ne deviennent donc pas automatiquement les poids initiaux d'A1.

Définir avant tout le sens des poids exportés : w[n−1] utilisés par le FIR ou w[n] après mise à jour. Conserver la même convention dans MATLAB, Model Composer et les CSV.

## H — Définir les formats et conversions

Les principales entrées adaptatives démarrent en Fix16,14. Construire une table entrée/désiré/produit/somme/erreur/μe/correction/poids avec largeur, point binaire, signe, arrondi et overflow.

Le registre de poids doit avoir une largeur finie déclarée : ne pas laisser une croissance indéfinie dans la rétroaction. Reprendre Fix16,14 pour les poids est une hypothèse de départ possible à faire vérifier ; l'énoncé ne fixe pas tous les nœuds internes à 16 bits.

Justifier les conversions aux frontières des registres et leur reproduction exacte dans MATLAB. Ne pas reprendre une constante binaire ou un registre du Lab B2 sans vérifier son point binaire.

## I — Développer la référence MATLAB indépendante

Créer `A1_LMS_reference.m` avant de figer le modèle matériel. L'ordre minimal de la boucle est :

```matlab
% Pseudocode : appliquer les quantifications définies dans le contrat.
xvec = [x(n); historique];
w_old = w;
y(n) = w_old.' * xvec;
e(n) = d(n) - y(n);
dw = 0.25 * e(n) * xvec;
w = w_old + dw;
% Exporter les poids à l'instant annoncé, puis avancer l'historique.
```

Ce pseudocode ne remplace pas une simulation bit à bit : coder les conversions, saturations ou wrap-around aux mêmes endroits que le matériel. Vérifier aussi le LMS en haute précision sur quelques échantillons pour comprendre l'algorithme.

## J — Vérifier à la main les premiers échantillons

Avec les poids initiaux nuls, y[0] doit être nul. Calculer e[0] puis les premières corrections avec μ = 0,25 et l'historique nul. Vérifier le signe de `d−y` et les indices des cinq taps.

Créer un petit tableau contenant xvec, w_old, y, e, μe et w_new pour plusieurs pas. Il doit montrer que la mise à jour courante n'est pas réutilisée prématurément dans y[n].

## K — Construire A1 dans Model Composer

1. Copier le FIR A0 dans `A1_LMS.slx`.
2. Remplacer les cinq constantes par les cinq coefficients enregistrés.
3. Séparer un sous-système FIR et un sous-système de mise à jour LMS.
4. Ajouter la soustraction d−y, le facteur μ et les cinq corrections.
5. Stocker les nouveaux poids pour l'échantillon suivant.
6. Exporter y, e et les cinq poids à l'instant défini.
7. Afficher les types et contrôler chaque conversion.
8. Vérifier que les retours de poids possèdent les états requis et qu'aucune boucle algébrique instantanée n'est créée.

La constante μ = 0,25 est exactement représentable en binaire ; toute réalisation par multiplication ou décalage doit toutefois conserver la précision, le signe et le comportement d'arrondi annoncés.

## L — Simuler et mesurer la latence

Utiliser des impulsions, des zéros, des bornes signées et de petites séquences explicables, puis le jeu officiel complet. Mesurer la correspondance entre entrée, sortie, erreur et poids.

Déclarer les latences en cycles de base et, si nécessaire, en échantillons. Avec deux cycles de base par échantillon, ces unités ne sont pas interchangeables. Consigner l'alignement au lieu de rechercher un décalage qui masque une erreur.

## M — Produire les CSV et recalculer les erreurs

`A1_LMS_signals.csv` doit permettre de retrouver indice, x, d, y MATLAB/MC, e MATLAB/MC, différences et erreurs absolues. `A1_LMS_weights.csv` contient les cinq poids MATLAB et MC pour les 2 000 échantillons.

Calculer : Emax_y, MAE_y, MSE_y, Emax_e, MSE_e, cinq E_wk,max et leur maximum E_w,max. Vérifier les dimensions, les valeurs finies et l'instant d'export des poids.

Pour une référence bit-exacte et des conversions identiques, chercher l'égalité exacte. Si une tolérance est retenue, la justifier avant de conclure, avec son unité et sa relation au LSB. Ne pas ajuster la tolérance après coup pour faire passer une architecture incorrecte.

## N — Mesurer la convergence

Appliquer les mêmes fenêtres à A1, A2 et A3 :

```matlab
MSE_start = mean(e(1:200).^2);
MSE_ss    = mean(e(1801:2000).^2);
Ge_dB     = 10*log10(MSE_start/MSE_ss);
```

Ici e est l'erreur LMS d−y, pas la différence MATLAB/MC. Avec un CSV indexé de 0 à 1 999, les fenêtres correspondent à n = 0…199 et 1 800…1 999.

Si un dénominateur est nul, déclarer le cas Inf ou non défini et sa cause ; ne pas ajouter un epsilon caché. Donner les cinq poids finaux et commenter la stabilité sur le jeu testé.

## O — Produire les quatre familles de figures

1. d, y MATLAB et y MC superposés.
2. e MATLAB et e MC.
3. e² ou moyenne glissante dont la fenêtre est définie.
4. Trajectoires w0 à w4, avec les courbes MATLAB/MC.

Ajouter les erreurs de validation lorsque nécessaire. Axes, unités, légendes, nombre d'échantillons et interprétation doivent être lisibles. Une capture seule ne remplace pas les CSV.

## P — Synthétiser sous le contrat commun

Conserver FPGA, Tclk = 25 ns, Ts = 50 ns et méthode de collecte. Reproduire la convention d'interface d'A0 ou faire acter un changement commun et revalider toutes les comparaisons concernées.

Ne pas ajouter un pipeline uniquement pour faire passer A1 : le but est de mesurer la boucle conventionnelle. Garder les rapports bruts et déclarer honnêtement un FAIL temporel si la contrainte n'est pas respectée.

## Q — Analyser le chemin et la boucle réelle

Sélectionner le pire chemin Vivado, puis noter source, destination, budget, délai logique/routage, niveaux et opérateurs. Revenir aux blocs du modèle.

Dessiner `w → y → e → μe → Δw → w`. Compter les multiplications et additions **traversées séquentiellement**, pas tous les opérateurs du design. Écrire `T_loop ≈ N_M T_M + N_A T_A`, avec la provenance des délais T_M/T_A.

Expliquer pourquoi insérer un registre dans cette dépendance peut changer les poids utilisés. Cette analyse doit fournir à Aziz le goulot à transformer.

## R — Compléter ressources et comparaison A0–A1

Relever LUT, FF, DSP, BRAM, latence et Fmax. Relier les surcoûts aux soustractions, corrections et registres de poids.

Compléter les lignes A1 des fichiers communs, selon les colonnes minimales de l'annexe A :

```text
timing_comparison.csv : architecture,target_clock_ns,critical_path_ns,wns_ns,
estimated_fmax_mhz,startpoint,endpoint,logic_levels,dominant_operator_chain,timing_pass
resource_comparison.csv : architecture,lut,ff,dsp,bram,latency_cycles,estimated_fmax_mhz
```

La méthode Fmax doit lire la classe de chemin : demi-période, période ou multicycle. A0 utilise une demi-période sur son chemin limitant ; ne pas recopier son facteur à l'aveugle.

## S — Constituer le dossier remis à Aziz

Fournir modèle A1 figé, référence MATLAB, paramètres, formats, initialisations, d[n] complet, CSV, figures, rapports bruts, graphe de dépendance, latence, règles d'alignement et commit.

Une A1 fonctionnellement correcte mais en FAIL de timing peut servir de baseline documentée pour l'optimisation. Elle ne doit pas être annoncée comme fonctionnant à 25 ns. Une erreur numérique inexpliquée ou des données officielles incomplètes empêchent de présenter la validation A1 comme terminée.

## T — Faire vérifier A1 par Mourad

Demander à Mourad de recalculer les métriques depuis tes CSV et de contrôler l'ordre w_old/w_new, μ et le chemin de rétroaction. Fournir une commande de reproduction et un exemple calculé.

Enregistrer sa méthode réelle et ses valeurs. Corriger un écart puis revalider ; ne pas renseigner PASS à sa place.

## U — Préparer ta proposition indépendante et ta recherche

Avant de sélectionner l'architecture optimisée, proposer indépendamment une organisation compatible avec l'algorithme cible et D1 = 5, D2 = 3. Conserver dessin, hypothèses, coûts/risques et sources ; ne pas harmoniser les dessins avant leur comparaison.

Question autonome possible : « Comment les retards de mise à jour des poids changent-ils les dépendances et la convergence du LMS ? » Analyser au moins trois sources autonomes, comparer au moins deux, documenter une décision et fournir `research_<initiales>.pdf`. Les références imposées du cours ne suffisent pas seules.

## V — Vérifier les gains et SNRq en fin de projet

**Vérification proposée pour Haroun, non encore réalisée :** recalculer les gains de chemin critique A1→A2→A3 et le SNRq de la précision finale d'Hatem depuis les CSV et rapports sources. Contrôler la formule, les bases des pourcentages et la référence haute précision.

Tracer cette vérification indépendante dans `team_cross_checks.csv`. Elle répond à l'exigence de contrôle des gains et du SNRq par un second membre.

## W — Fournir tes contributions collectives

Contribuer au coût de baseline A1 pour le NRE, aux limites, aux défauts rencontrés, à la provenance et à la fiche de compréhension partagée. Fournir les preuves de tes Labs A/B si elles servent au cross-flow.

Une estimation HLS, un résultat après synthèse et un résultat après routage doivent garder leurs statuts distincts. Hatem consolide le rapport, mais chaque auteur fournit ses preuves.

## X — Documenter le rapport technique A1

Sections attendues : équations et ordre de calcul, schéma, table des formats, référence et alignement, validation y/e/w, convergence, ressources, chemin de boucle, comparaison A0–A1 et limites.

Chaque chiffre doit conduire à un fichier. Expliquer pourquoi A2 est nécessaire à partir d'une dépendance ou d'une mesure réelle, pas d'un gain supposé.

## Y — Enregistrer et transmettre une version claire

Messages simples : `Ajouter A1`, `Valider A1`.

```powershell
git status
git add model_composer/A1_LMS matlab/A1 data/csv synthesis/A1 figures/A1
git commit -m "Ajouter A1"
git push -u origin A1-LMS
git rev-parse HEAD
```

Adapter les chemins réellement créés et vérifier les fichiers sélectionnés. Ne pas écraser les résultats A0 ou la branche d'un autre membre. Fusionner la version prête dans `main` selon l'organisation de l'équipe, sans push forcé.

## Z — Checklist de sortie et noms canoniques

- [ ] x et d officiels complets et alignés.
- [ ] μ = 0,25 ; conditions initiales et poids exportés explicités.
- [ ] Référence indépendante et modèle cohérents numériquement.
- [ ] 2 000 lignes officielles de signaux et poids, latence documentée.
- [ ] Convergence calculée avec les deux fenêtres imposées.
- [ ] Ressources, STA, cross-probing et boucle analysés.
- [ ] Vérification de Mourad consignée, ou écart encore déclaré.
- [ ] Commit et mode de reproduction transmis à Aziz.

Pour le ZIP final : `00_MODELS/A1_LMS.slx`, `01_CSV/A1_LMS_signals.csv`, `01_CSV/A1_LMS_weights.csv`, `02_MATLAB_VALIDATION/A1_LMS_reference.m`, `03_TIMING_RESOURCES/A1_timing_summary.rpt` et `A1_utilization.rpt`.
