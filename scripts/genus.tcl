#set variable definations
set design risc16_top
set clk_period 5

set rep_dir reports_slow
set net_dir netlists_slow

file mkdir $rep_dir
file mkdir $net_dir

read_hdl { ./alu.v ./regfile.v ./control_unit.v ./imm_gen.v ./risc16_top.v }
read_libs slow.lib

elaborate $design
current_design $design

create_clock -name clk -period $clk_period [get_ports clk]
set_input_delay 0.01 [all_inputs] -clock [get_clocks clk]

set_output_delay 0.01 [all_outputs] -clock [get_clocks clk]

set_db syn_generic_effort medium
set_db syn_map_effort medium
set_db syn_opt_effort low

syn_generic
write_hdl > ./${net_dir}/${design}_ti_netlist.v

syn_map
write_hdl > ./${net_dir}/${design}_tm_netlist.v

syn_opt
write_hdl > ./${net_dir}/${design}_netlist.v

write_sdc > ${design}.sdc

report_area > ./${rep_dir}/${design}_area.rpt
report_power > ./${rep_dir}/${design}_power.rpt
report_timing > ./${rep_dir}/${design}_timing2.rpt
report_qor > ./${rep_dir}/${design}_qor.rpt
report_gates > ./${rep_dir}/${design}_gates.rpt


