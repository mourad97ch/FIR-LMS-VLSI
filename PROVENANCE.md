# Provenance des éléments A0

La licence MIT couvre le code et la documentation originaux de Mourad Chrami.
Elle ne remplace pas les licences AMD/MathWorks et ne revendique pas de droits
sur les documents ou codes fournis dans le cours. Ce choix permet la reprise
du code original avec conservation de la notice ; les sources externes restent
soumises à leurs propres conditions.

| Élément | Origine et traitement |
|---|---|
| Exigences A0 et cible FPGA | Énoncé GEI1064, projet de session, Automne 2026. Le PDF n'est pas reproduit ici. |
| Entrées numériques | 2 000 valeurs de `yn.txt` du Lab A2, conservées sans nouveau tirage ; réutilisation confirmée par Mourad. |
| Coefficients fixes | Canal h des Labs A1/A2 : 0,5976 ; 0,02873 ; −0,1360 ; 0,02210 ; 0,00964, quantifiés en Fix16,14. |
| Référence désirée pour A1 | `inp.txt` du Lab A2, seulement 300 valeurs ; aucune complétion artificielle. |
| Modèle et scripts A0 | Contribution de Mourad avec assistance outillée déclarée dans `EXTERNAL_TOOL_USE.md`. |
| Blocs Model Composer | Bibliothèque AMD HDL 2022.2 ; composants soumis aux conditions AMD. Le Hub a été initialisé à partir du contrôleur d'un exemple Complex Multiplier ; son datapath n'a pas été repris. |
| Correction des AddSub | Option officielle « Use behavioral HDL », précision Full, latence 0 ; aucune modification d'une IP protégée. |
| Figures MATLAB et captures du modèle | Produites à partir des simulations et du modèle A0 retenu. |
| Ressources et STA | Rapports bruts de Vivado 2022.2.2, sur xc7k160tfbg676-3, sous le contrat temporel déclaré. |

Les dossiers de SDK, fichiers de licence, netlists protégées générées et
checkpoints ne sont pas publiés dans Git. Les preuves brutes sélectionnées
et les scripts de reproduction sont conservés ; le ZIP local contient aussi
les éléments binaires de validation. Le dépôt n'affirme aucune validation
physique complète ni sur carte.
