set here [file dirname [file normalize [info script]]]
create_project -in_memory -part xc7k160tfbg676-3
read_vhdl -vhdl2008 $here/a2_rla.vhd
synth_design -top a2_rla -part xc7k160tfbg676-3
create_clock -name clk -period 25 [get_ports clk]
set inputs [get_ports -filter {DIRECTION == IN && NAME != clk}]
set outputs [get_ports -filter {DIRECTION == OUT}]
set_input_delay -clock clk -clock_fall -max 0 $inputs
set_input_delay -clock clk -clock_fall -min 0 $inputs
set_output_delay -clock clk -max 0 $outputs
set_output_delay -clock clk -min 0 $outputs
report_utilization -file $here/A2_VHDL_utilization.rpt
report_timing_summary -report_unconstrained -file $here/A2_VHDL_timing_summary.rpt
report_timing -max_paths 10 -input_pins -file $here/A2_VHDL_critical_paths.rpt
report_timing -from [all_registers] -to [all_registers] -max_paths 10 -input_pins -file $here/A2_VHDL_register_paths.rpt
check_timing -verbose -file $here/A2_VHDL_check_timing.rpt
write_verilog -force -mode funcsim -rename_top a2_rla_netlist $here/A2_VHDL_funcsim.v
