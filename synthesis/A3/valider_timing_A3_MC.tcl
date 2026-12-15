# Usage : vivado -mode batch -source valider_timing_A3_MC.tcl -tclargs <checkpoint_MC>
# Ce script exige le checkpoint reel genere par Model Composer.
if {$argc != 1} {error "Fournir le checkpoint post-synthese Model Composer"}
set checkpoint [file normalize [lindex $argv 0]]
if {![file exists $checkpoint]} {error "Checkpoint absent : $checkpoint"}
set out [file join [file dirname [file normalize [info script]]] MC_regenerated]
file mkdir $out
open_checkpoint $checkpoint
if {![llength [get_clocks]]} {create_clock -name clk -period 25 [get_ports clk]}
set clocks [get_clocks]
if {[llength $clocks] != 1} {error "Verifier manuellement les domaines d'horloge"}
if {abs([get_property PERIOD $clocks]-25) > 0.001} {error "Horloge differente du contrat 25 ns"}
report_timing_summary -report_unconstrained -file $out/A3_MC_timing_native.rpt
set inputs [get_ports -filter {DIRECTION == IN && NAME !~ *clk*}]
set outputs [get_ports -filter {DIRECTION == OUT}]
set_input_delay -clock $clocks -clock_fall -max 0 $inputs
set_input_delay -clock $clocks -clock_fall -min 0 $inputs
set_output_delay -clock $clocks -max 0 $outputs
set_output_delay -clock $clocks -min 0 $outputs
if {![llength [get_timing_paths -from $inputs -to [all_registers] -max_paths 1]]} {
    error "Chemin entree-registre absent dans A3"
}
if {![llength [get_timing_paths -from [all_registers] -to $outputs -max_paths 1]]} {
    error "Chemin registre-sortie absent dans A3"
}
report_timing_summary -report_unconstrained -file $out/A3_MC_timing_summary.rpt
report_timing -max_paths 10 -input_pins -file $out/A3_MC_critical_paths.rpt
report_timing -from [all_registers] -to [all_registers] -max_paths 10 -input_pins -file $out/A3_MC_register_paths.rpt
set weightRegs [filter [all_registers] {NAME =~ *etat_w*}]
if {![llength $weightRegs]} {error "Registres de poids introuvables pour analyser la boucle"}
report_timing -from $weightRegs -to $weightRegs -max_paths 5 -input_pins -file $out/A3_MC_weight_loops.rpt
report_timing -from $inputs -to [all_registers] -max_paths 5 -input_pins -file $out/A3_MC_input_register.rpt
report_timing -from [all_registers] -to $outputs -max_paths 5 -input_pins -file $out/A3_MC_register_output.rpt
report_utilization -file $out/A3_MC_utilization.rpt
report_utilization -hierarchical -file $out/A3_MC_utilization_hierarchical.rpt
report_exceptions -file $out/A3_MC_exceptions.rpt
check_timing -verbose -file $out/A3_MC_check_timing.rpt
write_checkpoint -force $out/A3_MC_analyzed.dcp
write_verilog -force -mode funcsim -rename_top A3_MC_netlist $out/A3_MC_funcsim.v
write_xdc -force $out/A3_MC_constraints.xdc
puts A3_MC_TIMING_REPORTS_CREATED
exit
