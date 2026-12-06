report_area > ./reports/final_area.rpt
report_power > ./reports/final_power.rpt
report_timing > ./reports/final_timing.rpt


verify_drc -report ./reports/final_drc.rpt
verify_connectivity -report ./reports/final_connectivity.rpt
