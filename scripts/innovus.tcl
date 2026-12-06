#Initialization

proc init_design_flow {} {
   global init_lef_file
   global init_verilog
   global init_top_cell

    # Read physical libraries
    set init_lef_file { /home/cadence/install/FOUNDRY/digital/90nm/dig/lef/gsclib090_translated.lef /home/cadence/install/FOUNDRY/digital/90nm/dig/lef/gsclib090_tech.lef }

    set init_verilog {../netlists_slow/risc16_top_netlist.v}
    set init_top_cell risc16_top

    set ::init_pwr_net {VDD}
    set ::init_gnd_net {VSS}

    # Read timing libraries / MMMC setup
    # Timing libraries
    create_library_set -name slow_lib \
        -timing [list ../slow.lib]

    create_library_set -name typical_lib \
        -timing [list ../typical.lib]

    create_library_set -name fast_lib \
        -timing [list ../fast.lib]

    # Constraint modes
    create_constraint_mode -name func_mode \
        -sdc_files [list ../risc16_top.sdc]

    # Delay corners
    create_delay_corner -name slow_corner \
        -library_set slow_lib

    create_delay_corner -name typical_corner \
        -library_set typical_lib

    create_delay_corner -name fast_corner \
        -library_set fast_lib

    # Analysis views
    create_analysis_view -name slow_view \
        -constraint_mode func_mode \
        -delay_corner slow_corner

    create_analysis_view -name typical_view \
        -constraint_mode func_mode \
        -delay_corner typical_corner

    create_analysis_view -name fast_view \
        -constraint_mode func_mode \
        -delay_corner fast_corner

    # Initialize design
    init_design -setup slow_view -hold fast_view

    # Set active views
    set_analysis_view \
        -setup {slow_view} \
        -hold  {fast_view}

    # Basic checks
    checkDesign -all

    # Save checkpoint
    saveDesign 01_init
}

# Helper: build a bus pin list, e.g. bus_pins imem_data 16 -> imem_data[0] ... imem_data[15]
proc bus_pins {name n} {
    set l {}
    for {set i 0} {$i < $n} {incr i} {
        lappend l "${name}\[$i\]"
    }
    return $l
}

#Phy Setup
proc floorplan {} {
    floorPlan -r 1.0 0.5 10 10 10 10

    # Left edge: instruction input bus + reset
    editPin -fixOverlap 1 -spreadDirection clockwise -edge 0 -layer 2 -spreadType side \
        -pin [concat {rst_n} [bus_pins imem_data 16]]

    # Top edge: clock + instruction address bus
    editPin -fixOverlap 1 -spreadDirection clockwise -edge 1 -layer 1 -spreadType side \
        -pin [concat {clk} [bus_pins imem_addr 16]]

    # Right edge: data memory address, write data, write enable
    editPin -fixOverlap 1 -spreadDirection clockwise -edge 2 -layer 2 -spreadType side \
        -pin [concat [bus_pins dmem_addr 16] [bus_pins dmem_wdata 16] {dmem_we}]

    # Bottom edge: data memory read data bus
    editPin -pinWidth 0.12 -pinDepth 0.585 -fixOverlap 1 -spreadDirection clockwise -edge 3 -layer 1 -spreadType side \
        -pin [bus_pins dmem_rdata 16]

    saveDesign 02_floorplan
}

proc powerplan {} {
    addRing -nets {VDD VSS} -type core_rings -follow core -layer {top Metal3 bottom Metal3 left Metal4 right Metal4} -width {top 1.8 bottom 1.8 left 1.8 right 1.8} -spacing {top 1.8 bottom 1.8 left 1.8 right 1.8} -offset {top 1.8 bottom 1.8 left 1.8 right 1.8} -center 0 -threshold 0 -jog_distance 0 -snap_wire_center_to_grid None

    addStripe -nets {VDD VSS} -layer Metal3 -direction horizontal -width 1.8 -spacing 1.8 -set_to_set_distance 20 -start_from bottom -start_offset 10 -switch_layer_over_obs false -max_same_layer_jog_length 2 -padcore_ring_top_layer_limit Metal9 -padcore_ring_bottom_layer_limit Metal1 -block_ring_top_layer_limit Metal9 -block_ring_bottom_layer_limit Metal1 -use_wire_group 0 -snap_wire_center_to_grid None

    addStripe -nets {VDD VSS} -layer Metal4 -direction vertical -width 1.8 -spacing 1.8 -set_to_set_distance 20 -start_from left -start_offset 10 -switch_layer_over_obs false -max_same_layer_jog_length 2 -padcore_ring_top_layer_limit Metal9 -padcore_ring_bottom_layer_limit Metal1 -block_ring_top_layer_limit Metal9 -block_ring_bottom_layer_limit Metal1 -use_wire_group 0 -snap_wire_center_to_grid None

    sroute -connect { blockPin padPin padRing corePin floatingStripe } -layerChangeRange { Metal1(1) Metal5(5) } -blockPinTarget { nearestTarget } -padPinPortConnect { allPort oneGeom } -padPinTarget { nearestTarget } -corePinTarget { firstAfterRowEnd } -floatingStripeTarget { blockring padring ring stripe ringpin blockpin followpin } -allowJogging 1 -crossoverViaLayerRange { Metal1(1) Metal9(9) } -nets { VDD VSS } -allowLayerChange 1 -blockPin useLef -targetViaLayerRange { Metal1(1) Metal9(9) }
}

proc placement {} {
    place_design
    setOptMode -fixCap true -fixTran true -fixFanoutLoad false
    optDesign -preCTS
    timeDesign -preCTS -outDir ./preCTS
    saveDesign 04_placement
}

proc cts {} {
    set_ccopt_property target_max_trans 0.5
    set_ccopt_property buffer_cells { CLKBUFX2 CLKBUFX20 CLKBUFX3 CLKBUFX4 CLKBUFX6 CLKBUFX8 CLKBUFX12 CLKBUFX16 }
    set_ccopt_property inverter_cells { CLKINVX1 CLKINVX12 CLKINVX16 CLKINVX2 CLKINVX20 CLKINVX3 CLKINVX4 CLKINVX6 CLKINVX8 }
    ccopt_design -cts
    report_ccopt_clock_trees -file cts_clock_trees.rpt
    report_ccopt_skew_groups -file cts_skew_groups.rpt
    timeDesign -postCTS -outDir ./postCTS
    saveDesign 05_cts
}

proc Route {} {
    setAnalysisMode -analysisType onChipVariation -cppr both

    setNanoRouteMode -quiet -routeWithTimingDriven 1
    setNanoRouteMode -quiet -routeTdrEffort 3
    setNanoRouteMode -quiet -routeTopRoutingLayer 9
    setNanoRouteMode -quiet -routeBottomRoutingLayer 1
    setNanoRouteMode -quiet -drouteEndIteration 1
    setNanoRouteMode -quiet -routeWithTimingDriven true
    setNanoRouteMode -quiet -routeWithSiDriven false
    routeDesign -globalDetail
}

#Main script
init_design_flow
floorplan
powerplan
placement
cts
Route
