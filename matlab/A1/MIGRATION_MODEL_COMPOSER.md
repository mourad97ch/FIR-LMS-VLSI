# Reprise A1 dans Model Composer 2022.2

Reprise executee : le modele natif A1_LMS.slx a ete simule sous R2021b
Update 8 / MC 2022.2. Les 2000 points du jeu commun donnent zero ecart sur
y/e/les cinq poids. Generation HDL et synthese MC executees : 395 LUT,
150 FF, 16 DSP. Netlist : 2000 points, zero erreur. WNS=-7.703 ns,
WHS=+0.184 ns ; setup global FAIL, hold PASS. Les rapports et l'analyse
de boucle sont dans synthesis/A1/MC_regenerated.

Le fichier `A1_LMS_Simulink_R2025a.slx` est un modèle numérique exécuté, pas un
modèle contenant des blocs HDL AMD. Ne pas le renommer simplement `A1_LMS.slx`
pour annoncer une conformité Model Composer.

## Datapath à reproduire

1. Reprendre le datapath A0 et son contrat Ts/Tclk ; utiliser le Hub natif
   vmcUtilities/Vitis Model Composer Hub pour eviter le crash du controleur historique.
2. Garder les cinq produits FIR et la chaîne de sommes pleine précision.
3. Remplacer les cinq constantes par les sorties des registres de poids.
4. Les échantillons x et d passent par Gateway In signé Fix16,14.
5. Convertir y en Fix16,14, calculer d-y, puis convertir l'erreur en Fix16,14.
6. Calculer mu*e en pleine précision avec mu = 0,25 exactement représenté.
7. Multiplier cette valeur par chacun des cinq échantillons retardés.
8. Ajouter la correction au poids ancien en pleine précision, puis convertir
   la somme en Fix16,14 et la mémoriser pour l'échantillon suivant.
9. Exporter y, e et les cinq poids **après mise à jour**, en conservant les poids
   anciens dans le chemin FIR. L'échantillon courant ne doit pas utiliser w_new.

## États, latences et conversions

- Historique x : quatre retards d'un **échantillon**, soit deux cycles de base
  de 25 ns. La gestion CE du modèle A0 est la référence pour le nouveau modèle.
- États de poids : un retard d'un échantillon et initialisation nulle.
- Aucun pipeline ajouté dans les multiplications ou additions de référence.
- y : Fix36,28 ; erreur et poids : Fix16,14 ; saturation signée aux conversions.
- L'arrondi du candidat est au plus proche, égalités loin de zéro. Vérifier ce
  comportement sur ±0,5 LSB et ±1,5 LSB dans MC ; ne pas sélectionner un mode
  d'arrondi seulement d'après un nom ressemblant.
- Si la politique d'arrondi retenue en équipe diffère, modifier ensemble la
  référence, le modèle et les tests ; revalider toutes les métriques.

## Validation de reprise

Avant les données officielles, exporter le cas `DEMO_GENERE_2000` et comparer
chaque mot y/e/w avec les CSV du candidat. Les sorties Simulink ne sont pas
des sorties Model Composer : générer de nouvelles colonnes y_mc/e_mc/w_mc.
Mesurer la latence et les horodatages ; ne pas chercher un décalage libre qui
masquerait une mauvaise dépendance de coefficients.

Le jeu commun régénéré est `data/inputs/common_regenerated/common_inputs.mat`.
Il contient 2000 x et 2000 d, une graine fixe et la provenance de génération.
Utiliser les deux vecteurs ensemble dans A0–A3 : ne pas reprendre l'ancien
yn.txt avec les nouveaux désirés. Le professeur n'ayant pas distribué de jeu
complet selon l'utilisateur, les données sont identifiées comme régénérées
depuis la méthode du script du cours et non comme fichier fourni.

Commandes sur le poste MC compatible :

```matlab
addpath('matlab/A1');
dataset='data/inputs/common_regenerated/common_inputs.mat';
valider_A1_ModelComposer(dataset,'regenerated');
```

## Timing

Générer/synthétiser réellement le modèle MC et exporter ses propres rapports.
La variante VHDL directe possède ses rapports séparés : ils ne remplacent pas
ceux de MC. Conserver le contrat d'interface A0 ou documenter un changement
collectif. Vérifier setup, hold et couverture ; analyser la classe du pire
chemin avant d'estimer Fmax.

La vérification croisée de Mourad et la transmission à Aziz restent des actes
humains à consigner avec la méthode réellement utilisée. Ce document ne les
déclare pas accomplis.
