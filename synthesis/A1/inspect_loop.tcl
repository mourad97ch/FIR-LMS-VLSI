set here [file dirname [file normalize [info script]]]
open_checkpoint $here/vivado_direct/A1_VHDL_synth.dcp
report_timing -from [all_registers] -to [all_registers] -max_paths 5 -input_pins -file $here/vivado_direct/A1_VHDL_register_paths.rpt
report_timing -from [get_ports x*] -to [get_ports y*] -max_paths 3 -input_pins -file $here/vivado_direct/A1_VHDL_FIR_paths.rpt
exit
