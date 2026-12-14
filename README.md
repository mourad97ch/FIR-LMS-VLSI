# FIR-LMS-VLSI — GEI1064 — architecture A0

## A2 : validation native Model Composer terminee

Le modele `model_composer/A2_RLA/A2_RLA_D1_5_D2_3.slx` a ete construit
et simule sous MATLAB R2021b / Model Composer 2022.2 sur les 2000 couples
du jeu commun regenere de Haroun. Sorties y, erreurs e et cinq poids :
aucun ecart avec MATLAB ni avec la reference entiere independante.
La netlist issue de la synthese native reproduit aussi les 2000 points.

Mesures natives post-synthese : 853 LUT, 1216 FF, 16 DSP, 0 BRAM.
A 25 ns, WNS +2,030 ns, WHS +0,184 ns : setup et hold satisfaits
avec le contrat commun entre fronts descendant et montant (12,5 ns).
Le chemin critique dure 10,435 ns, de gw_x[15] a gw_out_e[14].
Il ne s'agit pas d'un resultat apres routage ou d'une mesure sur carte.
Les anciens rapports VHDL direct d'Aziz restent distincts ; ils ne sont
pas remplaces par ces mesures natives Model Composer.

Preuves, graphiques, CSV et metriques : `synthesis/A2/MC_regenerated/`.
Simulation reproductible : `matlab/A2/Valider_A2_Model_Composer.bat`.
Generation native : `matlab/A2/Generer_A2_Model_Composer.bat`.
Voir `report/A2/Architecture_A2.md` pour la derivation et les limites.

## A1 de Haroun : simulation, synthese et timing Model Composer mesures

Le modele natif `model_composer/A1_LMS/A1_LMS.slx` a ete genere et simule
avec Model Composer 2022.2 et MATLAB R2021b Update 8. Sur les 2000 couples
x/d du jeu commun regenere, y, e et les cinq poids apres mise a jour sont
exactement egaux a la reference MATLAB : Emax_y = Emax_e = Ew_max = 0.
Les CSV et metriques sont dans `synthesis/A1/MC_regenerated`.
MSE initiale = 0,031266345 ; MSE finale = 0,00012834324 ; Ge = 23,867 dB.
La generation HDL native et la synthese Vivado 2022.2.2 sont terminees :
395 LUT, 150 registres, 16 DSP, 0 BRAM. La netlist MC reproduit exactement
les 2000 sorties y/e/cinq poids. Timing post-synthese : WNS=-7,703 ns,
WHS=+0,184 ns. Le setup global echoue au contrat d'interface de 12,5 ns ;
le hold passe. Les chemins entre registres passent a 25 ns. Les rapports,
le cross-probing et les empreintes sont dans `synthesis/A1/MC_regenerated`.
Le probleme de licence initial et le crash du controleur historique sont
resolus ; A1 utilise le Hub natif installe. Le journal generation_error.log
conserve seulement l'ancien echec de licence. La verification croisee humaine
reste a consigner par l'equipe. Les chiffres VHDL directs ci-dessous sont
ceux de la variante historique, distincte du resultat MC.

### Essais anterieurs et variante VHDL directe

La branche `A1-LMS` ajoute un prototype **Simulink R2025a**, une référence
MATLAB indépendante et une variante **VHDL directe / Vivado 2022.2**.
Le modele R2025a reste un prototype numerique distinct du modele MC natif.
Les essais DEMO sur 2000 points donnent zéro écart y/e/poids dans Simulink,
le RTL et la netlist fonctionnelle. Le préfixe disponible de 300 références
est également vérifié dans Simulink. Les données DEMO sont identifiées.
Le STA VHDL direct échoue au contrat global : WNS = -9,106 ns.

Voir `matlab/A1/README_A1.md`, la procédure
`matlab/A1/MIGRATION_MODEL_COMPOSER.md` et
`report/A1/Rapport_A1_JeuCommun.pdf` pour les résultats actuels et limites.
Le précédent rapport R2025a décrit les essais DEMO historiques.
Un jeu complet x/d est maintenant régénéré selon la méthode du script fourni
du cours, graine 1064 : `data/inputs/common_regenerated`. Il remplace le
préfixe incomplet pour les nouveaux essais A1 ; les anciennes entrées et les
nouveaux désirés ne sont pas mélangés. La simulation Model Composer sur ce
jeu est validee. Le statut A0 décrit ci-dessous concerne ses essais historiques.

Responsable : Mourad Chrami. A0 fournit le FIR a coefficients fixes de
reference. Haroun reprend ensuite cette base pour A1 (FIR-LMS).

Depot public : https://github.com/mourad97ch/FIR-LMS-VLSI

Equipe : Mourad Chrami (`mourad97ch`), Haroun (`harounazzabi`),
Aziz (`medazizamiri5`) et Hatem (`ChaabaneHatem`).
Mourad realise A0 ; Haroun reprend A1 ; Aziz prepare A2 (D1=5, D2=3) ;
Hatem prepare A3 et l'integration finale. A1 est validee fonctionnellement
dans MC et en netlist ; son timing setup global est mesure en FAIL.
Les confirmations humaines de verification croisee restent a consigner.

Pour Haroun : cloner ce depot, consulter `synthesis/A0/RESULTATS_A0.txt`,
ouvrir `model_composer/A0_FIR/A0_FIR.slx` dans Model Composer R2021b et
conserver les formats ainsi que le contrat temporel documente avant A1.

## Parametres verifies dans l'enonce

- N = 5 taps, Ns = 2000 echantillons, historique initial nul.
- Entrees signees Fix16,14 : pas 2^-14, intervalle [-2, 2 - 2^-14].
- Ts = 50 ns, fs = 20 MHz.
- FPGA : xc7k160tfbg676-3.
- Outils imposes : MATLAB R2021a/R2021b, Model Composer et Vivado 2022.2.
- Tclk,target initial = 25 ns (40 MHz), distinct de Ts = 50 ns.
  Mourad a delegue ce choix apres consultation de la synthese B1-B3.
  Le chemin B3 de 21,572 ns motive cette valeur ; le nouveau format et
  la nouvelle cible imposent une nouvelle mesure. Aucun PASS timing suppose.
- A0 : ligne de delais, cinq produits, chaine de sommes, Gateway In/Out.
  Aucun ajout volontaire de registres pour ameliorer le timing de A0.

## Premiere base preparee

`model_composer/A0_FIR/A0_FIR.slx` utilise maintenant les vrais blocs HDL
Model Composer 2022.2 : Gateway In/Out, quatre Delay, cinq Mult et quatre
AddSub. Les produits et sommes ont une latence nulle et restent en pleine
precision : Fix32,28 puis Fix33,28 a Fix36,28.

MATLAB R2021b Update 8 est installe et active. Les essais locaux de 2000
sorties (impulsions et bornes Fix16,14) donnent Emax = 0 contre MATLAB.
Le fichier final a ete rouvert et compare a A0_FIR_reference : Emax = 0.
La latence observee sur impulsion est nulle en simulation fonctionnelle.
La validation sur les 2000 entrees du Lab A2 confirmees par Mourad donne
Emax = MAE = MSE = 0 et aucune sortie differente. Le HDL a ete genere et la
synthese native Model Composer est terminee : 135 LUT, 70 registres, 5 DSP.
La netlist generee reproduit exactement les 2000 sorties et 64 cas limites.
Le STA complet donne WNS +5,226 ns et WHS +0,184 ns : setup et hold PASS.
Le contrat d'interface applique les entrees sur le front descendant et lit
la sortie sur le front montant suivant : budget de 12,5 ns a Tclk=25 ns,
avec delais externes supposes nuls, comme dans le banc fonctionnel.
Ce resultat est post-synthese ; aucune validation physique sur carte.
Voir `verification_model_composer.txt` et `STATUT_A0.txt`.

Le Hub cible xc7k160tfbg676-3. Le sous-systeme FIR_5_taps est selectionne
pour la generation HDL avec 25 ns d'horloge et 25e-9 s de periode de base
Simulink. Les entrees arrivent toutes les 50e-9 s, soit deux cycles de base.
L'avertissement proposant une periode de base de 50e-9 s est conserve :
notre choix garde intentionnellement une horloge de 40 MHz pour 20 Mech/s.

Le Hub a ete initialise a partir du seul controleur de l'exemple officiel
AMD ComplexMultiplier (branche 2022.2), puis reconfigure pour A0. Aucun
datapath de cet exemple n'est utilise. Le modele contient notre FIR direct.
Le controleur local reutilisable est dans `support/A0_Hub_Template.slx`.
Source : https://github.com/Xilinx/Vitis_Model_Composer/tree/2022.2/Examples/HDL/AXI_IP/Complex_Multiplier

Pour ouvrir le modele avec le bon environnement, utiliser
`model_composer/A0_FIR/Ouvrir_A0_Model_Composer.bat`. Il ouvre MATLAB R2021b
avec Model Composer et affiche le datapath FIR. Une ouverture directe sous
R2025a n'est pas le flot valide pour ce projet.

`creer_A0_FIR_MC.m` reconstruit un candidat A0_FIR_MC.slx pour inspection ;
il ne remplace pas automatiquement le fichier final A0_FIR.slx. Le Hub local
de support permet cette reconstruction sans dependance aux fichiers temporaires.

`matlab/A0/A0_FIR_reference.m` calcule le FIR causal sans quantification
interne. Il accepte les valeurs effectivement appliquees au modele ; les
produits et sommes utilisent la pleine precision documentee ci-dessus.
Il ne produit aucun resultat officiel ni statut PASS tout seul.

Exemple didactique pour verifier l'ordre des taps (donnees non officielles) :

```matlab
addpath('matlab/A0');
y = A0_FIR_reference([1; zeros(6,1)], [1; 2; 3; 4; 5]);
assert(isequal(y, [1;2;3;4;5;0;0]));
```

## Provenance des donnees confirmees

Les scripts fournis des Labs A1/A2 generent 2000 valeurs et emploient le
canal h = [0.5976; 0.02873; -0.1360; 0.02210; 0.00964].
Mourad a confirme leur reutilisation pour A0. Le fichier existant
`Lab A2/yn.txt` contient 2000 entrees. Il est copie sans modification dans
`data/inputs/yn_Lab_A2_source.txt` ; son empreinte est dans parametres_A0.json.
Les references sont recalculees, aucune ancienne sortie n'est reutilisee.
Les entrees sont arrondies/saturees en Fix16,14 au Gateway In ; les cinq
coefficients fixes sont arrondis sur 14 bits fractionnaires. Aucune entree
du fichier confirme n'est saturee.

`matlab/A0/valider_A0_Lab_A2.m` reproduit la simulation, verifie les indices,
exporte les deux CSV A0 et cree les graphiques dans `figures/A0/`.
La reference MATLAB utilise les memes valeurs d'entree/coefficient
quantifiees ; l'effet de quantification par rapport au calcul double sur
les valeurs brutes est mesure separement (environ 3,0069e-5 au maximum).

Attention pour A1 : `Lab A2/inp.txt` ne contient que 300 references desirees.
Le fichier de signaux A0 conserve d_ref pour ces 300 valeurs et NaN ensuite.
Ces valeurs manquantes ne sont pas inventees et n'entrent pas dans les
metriques FIR A0. La reference desiree complete reste a obtenir pour A1.

Le Lab B1 FIR utilise 100 valeurs, 8 bits et cinq coefficients variant a
chaque echantillon. Il faut adapter sa methode, pas reutiliser ses donnees
comme celles du projet. L'enonce demande de regenerer les references.

Les jeux locaux d'impulsions et de bornes restent des essais supplementaires.
Ils ne remplacent pas l'essai sur les entrees confirmees du Lab A2.

## Etapes suivantes

La licence Model Composer est installee et reconnue. La generation HDL et
la synthese native ont reussi. L'ancien echec de licence est conserve dans
`synthesis/A0/journaux/ancienne_tentative_licence_absente.log`.
Les sources finales sont dans `synthesis/A0/generated_final` ; les mesures
sont dans `synthesis/A0/A0_utilization.rpt` et `A0_timing_summary.rpt`.
La correction utilise l'option officielle **Use behavioral HDL** des quatre
AddSub, de latence nulle. Elle evite le mapping incomplet de l'ancien core,
sans pipeline, retiming, changement de format ou nouvel arbre de sommes.
Voir [AddSub AMD 2022.2](https://docs.amd.com/r/2022.2-English/ug1483-model-composer-sys-gen-user-guide/AddSub).
Voir `synthesis/A0/RESULTATS_A0.txt` et `A0_validation_finale.json` pour le
contrat temporel, le chemin critique et les preuves.

1. Partager le choix initial de 25 ns avec l'equipe.
2. Generation HDL, synthese, ressources, timing et projection du chemin
   critique termines ; conserver les scripts et preuves avec le modele.
3. Faire verifier A0 puis transmettre le commit identifie a Haroun.
4. Completer la reference desiree pour les travaux A1-A3.

## Remise A0 : chemins canoniques dans le ZIP final

- 00_MODELS/A0_FIR.slx
- 01_CSV/A0_FIR_signals.csv
- 01_CSV/A0_FIR_coefficients.csv
- 02_MATLAB_VALIDATION/A0_FIR_reference.m
- 03_TIMING_RESOURCES/A0_timing_summary.rpt
- 03_TIMING_RESOURCES/A0_utilization.rpt

La licence MIT couvre les contributions originales de Mourad ; les limites
relatives aux sources externes sont indiquees dans `PROVENANCE.md`.
Les IP AMD generees, les checkpoints binaires et les caches sont exclus du
depot public ; ils peuvent etre regeneres avec les outils sous licence.
Le dossier local `A0_validation_finale` suit les chemins canoniques du ZIP.
Le depot conserve la structure de travail ci-dessus ; `EVIDENCE_INDEX.md`
relie les resultats A0 aux fichiers disponibles.
