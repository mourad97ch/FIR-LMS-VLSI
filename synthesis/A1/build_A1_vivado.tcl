# Flot VHDL direct alternatif, non Model Composer.
set here [file dirname [file normalize [info script]]]
set out $here/vivado_direct
file mkdir $out
create_project -in_memory -part xc7k160tfbg676-3
read_vhdl -vhdl2008 [list $here/rtl/a1_lms.vhd]
synth_design -top a1_lms -part xc7k160tfbg676-3
create_clock -name clk -period 25 [get_ports clk]
set inputs [get_ports -filter {DIRECTION == IN && NAME != clk}]
set outputs [get_ports -filter {DIRECTION == OUT}]
# Meme hypothese d'interface A0 : arrivees sur front descendant, capture montante.
set_input_delay -clock clk -clock_fall -max 0 $inputs
set_input_delay -clock clk -clock_fall -min 0 $inputs
set_output_delay -clock clk -max 0 $outputs
set_output_delay -clock clk -min 0 $outputs
# Pas de multicycle/false path : mesure conservatrice de tous les chemins.
report_utilization -file $out/A1_VHDL_utilization.rpt
report_timing_summary -report_unconstrained -file $out/A1_VHDL_timing_summary.rpt
report_timing -max_paths 10 -input_pins -file $out/A1_VHDL_critical_paths.rpt
report_utilization -hierarchical -file $out/A1_VHDL_hierarchy.rpt
check_timing -verbose -file $out/A1_VHDL_check_timing.rpt
write_checkpoint -force $out/A1_VHDL_synth.dcp
write_vhdl -force -mode funcsim -rename_top a1_lms_netlist $out/A1_VHDL_funcsim.vhd
puts "A1_VHDL_DIRECT_SYNTHESIS_COMPLETE"
exit
