set design risc16_top
set rep_dir reports_lec
read_library -lib slow.lib
read_design ./alu.v ./regfile.v ./control_unit.v ./imm_gen.v ./risc16_top.v -verilog -golden
read_design ./netlists_slow/risc16_top_netlist.v -verilog -revised
set_system_mode lec 


add_compared_points -all

set_system_mode lec
add_compared_points -al

compare
report_verification > ./${rep_dir}/${design}_lec.rpt

