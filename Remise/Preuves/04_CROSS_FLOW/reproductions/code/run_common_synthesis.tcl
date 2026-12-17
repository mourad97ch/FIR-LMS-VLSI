if {$argc != 3} {error "flow HLS_BASE/HLS_PARALLEL/VHDL, source_directory, output_directory"}
set flow [lindex $argv 0]
set source [file normalize [lindex $argv 1]]
set out [file normalize [lindex $argv 2]]
file mkdir $out
create_project -in_memory -part xc7k160tfbg676-3
if {$flow == "VHDL"} {
 read_vhdl -vhdl2008 [list [file join $source a1_lms.vhd]]
 set top a1_lms
 set clock_port clk
} else {
 foreach f [glob [file join $source *.vhd]] {read_vhdl -vhdl2008 [list $f]}
 set top cross_lms
 set clock_port ap_clk
}
set xf [open $out/common_constraints.xdc w]
puts $xf "create_clock -name clk -period 25 \[get_ports $clock_port\]"
puts $xf "set_input_delay -clock clk -clock_fall -max 0 \[get_ports -filter {DIRECTION == IN && NAME != $clock_port}\]"
puts $xf "set_input_delay -clock clk -clock_fall -min 0 \[get_ports -filter {DIRECTION == IN && NAME != $clock_port}\]"
puts $xf {set_output_delay -clock clk -max 0 [get_ports -filter {DIRECTION == OUT}]}
puts $xf {set_output_delay -clock clk -min 0 [get_ports -filter {DIRECTION == OUT}]}
close $xf
read_xdc [list $out/common_constraints.xdc]
synth_design -top $top -part xc7k160tfbg676-3 -mode out_of_context
create_clock -name clk -period 25 [get_ports $clock_port]
set inputs [get_ports -filter "DIRECTION == IN && NAME != $clock_port"]
set outputs [get_ports -filter {DIRECTION == OUT}]
set_input_delay -clock clk -clock_fall -max 0 $inputs
set_input_delay -clock clk -clock_fall -min 0 $inputs
set_output_delay -clock clk -max 0 $outputs
set_output_delay -clock clk -min 0 $outputs
report_timing_summary -report_unconstrained -file $out/${flow}_timing_summary.rpt
report_timing -max_paths 10 -input_pins -file $out/${flow}_critical_paths.rpt
report_utilization -file $out/${flow}_utilization.rpt
check_timing -verbose -file $out/${flow}_check_timing.rpt
write_checkpoint -force $out/${flow}_synth.dcp
if {$flow == "VHDL"} {write_vhdl -force -mode funcsim -rename_top a1_lms_netlist $out/VHDL_funcsim.vhd}
set path [lindex [get_timing_paths -delay_type max -max_paths 1] 0]
set wns [get_property SLACK $path]
set cpdelay [get_property DATAPATH_DELAY $path]
set whs [get_property SLACK [lindex [get_timing_paths -delay_type min -max_paths 1] 0]]
# Projection from the same netlist geometry; all input and register path groups.
set lower 1.0
set upper 150.0
for {set i 0} {$i < 16} {incr i} {
 set period [expr {($lower+$upper)/2.0}]
 create_clock -name clk -period $period [get_ports $clock_port]
 set s [get_property SLACK [lindex [get_timing_paths -delay_type max -max_paths 1] 0]]
 if {$s < 0} {set lower $period} else {set upper $period}
}
set probe [expr {ceil($upper*1000)/1000.0+0.001}]
create_clock -name clk -period $probe [get_ports $clock_port]
report_timing_summary -file $out/${flow}_frequency_probe.rpt
set f [open $out/${flow}_frequency.csv w]
puts $f "implementation_id,wns_ns,whs_ns,critical_path_ns,min_period_projected_ns,fmax_projected_mhz,probe_period_ns,stage"
puts $f "$flow,$wns,$whs,$cpdelay,$upper,[expr {1000.0/$upper}],$probe,post-synthesis estimated routing"
close $f
puts "CROSS_FLOW_SYNTHESIS_PASS $flow"
exit
