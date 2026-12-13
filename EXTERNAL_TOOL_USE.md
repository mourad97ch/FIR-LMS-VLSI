# Utilisation d'outils externes pour A0

## Ajout A1 - 13 décembre 2026

Codex a assisté la préparation des références, du prototype Simulink R2025a,
de la variante VHDL directe et de leurs tests, simulations, synthèse et rapport.
Les commandes MATLAB/Vivado ont réellement été exécutées. Les résultats A1
sont des essais DEMO et une vérification du préfixe disponible de 300 points,
pas une validation officielle Model Composer sur 2000 données du projet.
Le défaut de timing global VHDL (WNS -9,106 ns) est conservé et expliqué.
Aucune vérification humaine ni transmission à l'équipe n'est déclarée réalisée.
Le guide local 02_Haroun_A1.md n'est pas publié dans le dépôt.

## Travail A0 antérieur

Codex a assisté la préparation du modèle, des scripts MATLAB et de validation,
la configuration de Model Composer/Vivado, l'analyse des rapports et la rédaction.
Les commandes de simulation et de synthèse ont été réellement exécutées sur
les outils locaux ; les valeurs du rapport proviennent des fichiers de preuve.

Les résultats numériques ne sont pas une estimation générée par un modèle de
langage : 2 000 comparaisons MATLAB/Model Composer et 2 064 comparaisons de
netlist sont conservées. Le STA final utilise une convention d'entrée sur front
descendant et de lecture sur front montant, avec des délais externes nuls supposés.

L'assistance outillée ne remplace pas la compréhension, la vérification croisée
humaine ni la responsabilité technique des membres. Aucune vérification humaine
de Haroun, Aziz ou Hatem pour le projet de session n'est déclarée accomplie ici.
