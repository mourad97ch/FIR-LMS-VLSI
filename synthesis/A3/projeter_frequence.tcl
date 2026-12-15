# Projection uniquement post-synthese, sans modifier les checkpoints 25 ns.
set root [file dirname [file dirname [file dirname [file normalize [info script]]]]]
set result [open [file join $root synthesis A3 MC_regenerated frequency_projection.csv] w]
puts $result "architecture,Tmin_est_ns,Fmax_est_MHz,probe_period_ns,probe_WNS_ns,probe_WHS_ns,limiting_group"
foreach arch {A2 A3} {
 set out [file join $root synthesis $arch MC_regenerated]
 open_checkpoint [file join $out ${arch}_MC_analyzed.dcp]
 set inputs [get_ports -filter {DIRECTION == IN && NAME !~ *clk*}]
 set outputs [get_ports -filter {DIRECTION == OUT}]
 set pi [get_timing_paths -from $inputs -max_paths 1]
 set pr [get_timing_paths -from [all_registers] -max_paths 1]
 set need 0;set limiting ""
 foreach group {pi pr} {
  set path [set $group]
  set requirement [get_property REQUIREMENT $path]
  # Dans ces checkpoints sans exception, demi-cycle depuis les entrees,
  # cycle entier depuis les registres ; verifier avant toute extrapolation.
  if {$group eq "pi" && abs($requirement-12.5)>0.001} {error "Budget entree inattendu"}
  if {$group eq "pr" && abs($requirement-25)>0.001} {error "Budget registre inattendu"}
  set candidate [expr {25.0*($requirement-[get_property SLACK $path])/$requirement}]
  if {$candidate>$need} {set need $candidate;set limiting $group}
 }
 set probe [expr {$need+0.001}]
 create_clock -period $probe -name clk [get_ports clk]
 set_input_delay -clock [get_clocks clk] -clock_fall -max 0 $inputs
 set_input_delay -clock [get_clocks clk] -clock_fall -min 0 $inputs
 set_output_delay -clock [get_clocks clk] -max 0 $outputs
 set_output_delay -clock [get_clocks clk] -min 0 $outputs
 report_timing_summary -report_unconstrained -file [file join $out ${arch}_MC_frequency_projection.rpt]
 set wns [get_property SLACK [get_timing_paths -max_paths 1]]
 set whs [get_property SLACK [get_timing_paths -delay_type min -max_paths 1]]
 if {$wns < -0.002 || $whs < 0} {error "Projection non confirmee : WNS=$wns WHS=$whs"}
 puts $result "$arch,$need,[expr {1000.0/$need}],$probe,$wns,$whs,$limiting"
 close_design
}
close $result
puts A2_A3_FREQUENCY_PROJECTION_VERIFIED
exit
