# Pipelined_RISC-V_Processor_RTL_to_GDSII
Design and implementation of a pipelined RISC-V processor using Verilog HDL, covering RTL development, simulation, functional verification, logic synthesis, and physical design through the RTL-to-GDSII flow.
# Pipelined RISC-V Processor: RTL to GDSII

## Overview
This project focuses on the design and implementation of a pipelined RISC-V processor using Verilog HDL, covering the complete digital design flow from RTL development to physical design.

The processor aims to implement a modular architecture with instruction pipelining, hazard handling, and optimized execution.

## Objectives
- Design a pipelined RISC-V processor using Verilog.
- Implement instruction fetch, decode, execute, memory, and write-back stages.
- Develop hazard detection and data forwarding units.
- Verify processor functionality through simulation.
- Perform RTL synthesis and timing analysis.
- Explore the RTL-to-GDSII physical design flow.

## Architecture
The processor is planned around a five-stage pipeline:

1. IF – Instruction Fetch
2. ID – Instruction Decode
3. EX – Execute
4. MEM – Memory Access
5. WB – Write Back

## Tools & Technologies
- Verilog HDL
- SystemVerilog (verification)
- ModelSim / QuestaSim
- Vivado
- RTL Synthesis Tools
- Static Timing Analysis
- Physical Design Tools (OpenROAD / Innovus)

## Repository Structure
```text
Pipelined_RISC-V_Processor_RTL_to_GDSII/
│
├── rtl/             # Processor RTL modules
├── testbench/       # Simulation testbenches
├── simulation/      # Simulation results and waveforms
├── synthesis/       # Synthesis scripts and reports
├── physical_design/ # Floorplanning and physical design
├── constraints/     # Timing and design constraints
└── docs/            # Architecture and design documentation
```

## Project Status
🚧 In Development

## Expected Outcomes
- Functional pipelined RISC-V processor.
- Verified RTL implementation.
- Synthesis and timing reports.
- Physical design implementation.
- Final GDSII layout.

## Author
**Viswaj Mosangi**
Electronics Engineering | VLSI
