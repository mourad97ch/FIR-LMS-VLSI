# Simulations VHDL

Utiliser Vivado 2022.2.2. Les lanceurs écrivent leurs CSV et journaux dans un dossier de simulation séparé.

- **A0** — Suivre la [procédure A0](A0/README.md).
- **A1 à A3** — Exécuter `synthesis/A1/run_MC_netlist.ps1`, `synthesis/A2/run_MC_netlist.ps1` ou `synthesis/A3/run_MC_netlist.ps1`. L’option `-Netlist` sélectionne l’export fonctionnel. Les scripts `valider_timing_A2_MC.tcl` et `valider_timing_A3_MC.tcl` exportent les netlists VHDL. Pour A1, le banc VHDL utilise l’export fonctionnel Verilog de Vivado conservé avec les résultats.
- **A2 RTL** — Exécuter `synthesis/A2/run_A2_xsim.ps1`. Pour le post-synthèse, exécuter d’abord `build_A2_vivado.tcl`, puis utiliser `run_A2_xsim.ps1 -Netlist`.

Le banc A3 compare 2 001 cycles bruts et décale l’index de sortie d’un échantillon pour produire les 2 000 lignes utiles.
