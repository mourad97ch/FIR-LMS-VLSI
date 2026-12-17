# Simulation A0 en VHDL

Prérequis — Python 3 et Vivado 2022.2.2. Le script [valider_timing_A0.tcl](valider_timing_A0.tcl) exporte `A0_corrected_funcsim.vhd` depuis le checkpoint natif issu de Model Composer.

Depuis la racine du dépôt, générer les vecteurs puis lancer XSim avec la netlist exportée.

```powershell
python synthesis/A0/preparer_validation_netlist.py .\a0_sim --dataset common
./synthesis/A0/run_netlist.ps1 -Netlist .\A0_corrected_funcsim.vhd -WorkDirectory .\a0_sim
```

Le banc compare 2 000 sorties au modèle MATLAB et vérifie 64 vecteurs de limites et d’historique. Les valeurs comparées figurent dans `A0_netlist_results.csv`.
