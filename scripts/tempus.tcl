read_lib slow.lib
read_verilog ./netlists_slow/risc16_top_netlist.v
#read_netlist ./netlists/first_netlist.v -top first

read_lib -lef {/home/cadence/install/FOUNDRY/digital/90nm/dig/lef/gsclib090_translated.lef /home/cadence/install/FOUNDRY/digital/90nm/dig/lef/gsclib090_tech.lef}
#read_lib slow.lib
set_top_module risc16_top

read_sdc ./risc16_top.sdc

save_design -overwrite first_tempus
#write_design -tempus first_tempus
check_design -type timing -out_file design.rpt

check_library
check_timing
update_timing -full

report_timing

report_timing -late > ./tempus_rpt/setup_tempus.rpt
report_timing -early > ./tempus_rpt/hold_tempus.rpt
report_timing -max_slack 0

report_timing -early -max_slack 0 -max_path 20
