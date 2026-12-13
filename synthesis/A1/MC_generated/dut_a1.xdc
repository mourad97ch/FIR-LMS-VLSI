set rateCedut_a12 dut_a1_default_clock_driver/clockdriver/pipelined_ce.ce_pipeline[1].ce_reg/latency_gt_0.fd_array[1].reg_comp/fd_prim_array[0].bit_is_0.fdre_comp
set rateCellsdut_a12 [get_cells -of [filter [all_fanout -flat -endpoints [get_pins $rateCedut_a12/Q]] IS_ENABLE]]
set_multicycle_path -from $rateCellsdut_a12 -to $rateCellsdut_a12 -setup 2
set_multicycle_path -from $rateCellsdut_a12 -to $rateCellsdut_a12 -hold 1
