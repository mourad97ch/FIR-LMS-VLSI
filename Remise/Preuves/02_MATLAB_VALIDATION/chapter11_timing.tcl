# Existing MC-generated native checkpoint only. Identical interface contract.
if {$argc != 3} {error "checkpoint, outdir and configuration required"}
set checkpoint [file normalize [lindex $argv 0]]
set out [file normalize [lindex $argv 1]]
set config [lindex $argv 2]
file mkdir $out
open_checkpoint $checkpoint
set cp [get_ports clk]
create_clock -name clk -period 25 $cp
set c [get_clocks clk]
set inputs [get_ports -filter {DIRECTION == IN && NAME !~ *clk*}]
set outputs [get_ports -filter {DIRECTION == OUT}]
set_input_delay -clock $c -clock_fall -max 0 $inputs
set_input_delay -clock $c -clock_fall -min 0 $inputs
set_output_delay -clock $c -max 0 $outputs
set_output_delay -clock $c -min 0 $outputs
report_timing_summary -report_unconstrained -file $out/Chapter11_${config}_timing_summary.rpt
report_utilization -file $out/Chapter11_${config}_utilization.rpt
report_timing -max_paths 10 -input_pins -file $out/Chapter11_${config}_critical_paths.rpt
report_timing -from [all_registers] -to [all_registers] -max_paths 5 -input_pins -file $out/Chapter11_${config}_register_paths.rpt
check_timing -verbose -file $out/Chapter11_${config}_check_timing.rpt
set p [lindex [get_timing_paths -delay_type max -max_paths 1] 0]
set wns [get_property SLACK $p]
set delay [get_property DATAPATH_DELAY $p]
set hold [get_property SLACK [lindex [get_timing_paths -delay_type min -max_paths 1] 0]]
set lower 1.0
set upper 25.0
for {set i 0} {$i < 15} {incr i} {
 set t [expr {($lower+$upper)/2.0}]
 create_clock -name clk -period $t $cp
 set slack [get_property SLACK [lindex [get_timing_paths -delay_type max -max_paths 1] 0]]
 if {$slack < 0} {set lower $t} else {set upper $t}
}
set probe [expr {ceil($upper*1000.0)/1000.0 + 0.001}]
create_clock -name clk -period $probe $cp
report_timing_summary -file $out/Chapter11_${config}_frequency_probe.rpt
set fid [open $out/Chapter11_${config}_frequency.csv w]
puts $fid "configuration,wns_25_ns,whs_25_ns,critical_path_25_ns,min_period_projected_ns,fmax_projected_mhz,probe_period_ns,stage"
puts $fid "$config,$wns,$hold,$delay,$upper,[expr {1000.0/$upper}],$probe,post-synthesis estimated routing"
close $fid
puts CHAPTER11_TIMING_PASS
exit
