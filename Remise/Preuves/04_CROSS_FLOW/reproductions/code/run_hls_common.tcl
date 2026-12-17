set here [file dirname [file normalize [info script]]]
set source_root [file join $here sources]
if {![file isdirectory $source_root]} {set source_root $here}
set runroot [file normalize [file join $::env(TEMP) GEI1064_CROSS_HLS]]
file mkdir $runroot
set src [file join $runroot src]
file mkdir $src
foreach f [glob [file join $source_root HLS *]] {file copy -force $f $src}
file copy -force [file join $source_root vectors.txt] [file join $src vectors.txt]
cd $runroot
foreach variant {BASE PARALLEL} {
 open_project -reset $variant
 set_top cross_lms
 set flags "-std=c++11"
 if {$variant == "PARALLEL"} {append flags " -DFULL_PARALLEL"}
 add_files [file join $src cross_lms.cpp] -cflags $flags
 add_files [file join $src cross_lms.h]
 add_files -tb [file join $src cross_lms_tb.cpp] -cflags $flags
 add_files -tb [file join $src vectors.txt]
 open_solution common -flow_target vivado
 set_part {xc7k160tfbg676-3}
 create_clock -period 25 -name default
 set_clock_uncertainty 0.035
 config_compile -pipeline_loops 0
 config_rtl -reset all
 csim_design
 csynth_design
 cosim_design -rtl vhdl -tool xsim
 set out [file join $here runs HLS_$variant]
 file mkdir $out
 foreach f [glob [file join $runroot $variant common syn report *]] {file copy -force $f $out}
 foreach f [glob -nocomplain [file join $runroot $variant common sim report *]] {file copy -force $f $out}
 file copy -force [file join $runroot $variant common csim build cross_hls_results.csv] [file join $out csim_results.csv]
 puts "CROSS_HLS_VARIANT_COMPLETE $variant"
 close_project
}
exit
