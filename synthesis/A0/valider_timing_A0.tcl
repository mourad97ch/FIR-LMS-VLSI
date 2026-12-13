# Native behavioral-HDL output; no edits to the synthesized arithmetic.
set out [file dirname [file normalize [info script]]]
open_checkpoint $out/A0_native_synth.dcp
if {[llength [get_cells -quiet -hier -filter {REF_NAME == XORCY}]]} {error "Legacy XORCY cells remain"}
if {![llength [get_clocks]]} {create_clock -name clk -period 25 [get_ports clk]}
report_timing_summary -report_unconstrained -file $out/A0_timing_native.rpt
set inputs [get_ports -filter {DIRECTION == IN && NAME !~ *clk*}]
set outputs [get_ports -filter {DIRECTION == OUT}]
# Interface contract matching the testbench: input launched on falling edge,
# result captured on next rising edge, zero external data delays.
# This gives 12.5 ns to input-to-output paths at Tclk=25 ns.
# Native CE multicycles between history registers remain unchanged.
set_input_delay -clock [get_clocks] -clock_fall -max 0 $inputs
set_input_delay -clock [get_clocks] -clock_fall -min 0 $inputs
set_output_delay -clock [get_clocks] -max 0 $outputs
set_output_delay -clock [get_clocks] -min 0 $outputs
set paths [get_timing_paths -from $inputs -to $outputs -max_paths 1]
if {![llength $paths]} {error "Full arithmetic input/output timing path is missing"}
report_timing_summary -report_unconstrained -file $out/A0_timing_summary.rpt
report_timing -max_paths 10 -input_pins -file $out/A0_critical_paths.rpt
report_timing -from $inputs -to $outputs -max_paths 5 -input_pins -file $out/A0_input_output.rpt
report_utilization -file $out/A0_utilization.rpt
report_utilization -hierarchical -file $out/A0_utilization_hierarchical.rpt
report_exceptions -file $out/A0_exceptions.rpt
check_timing -verbose -file $out/A0_check_timing.rpt
write_checkpoint -force $out/A0_corrected_synth.dcp
write_verilog -force -mode funcsim -rename_top A0_corrected $out/A0_corrected_funcsim.v
write_xdc -force $out/A0_analysis_constraints.xdc
puts A0_CORRECTED_TIMING_COMPLETE
exit
