# Pipelined_RISC-V_Processor_RTL_to_GDSII

Design and physical implementation of a RISC processor in Verilog HDL through the complete ASIC **RTL-to-GDSII** flow using the Cadence EDA suite on a 90nm standard-cell library (`gsclib090`).

## Overview

This repository implements a modular 16-bit RISC processor core (`risc16_top`) from behavioral RTL through functional simulation, logic synthesis, formal equivalence checking, static timing analysis (STA), place-and-route physical design, physical verification, and final GDSII stream-out, serving as the complete end-to-end RTL-to-GDSII implementation foundation alongside ongoing pipelined RISC-V extensions.

## Processor Architecture (`risc16_top`)

- ** Core**: 16-bit datapath and instruction width with external instruction (`imem`) and data (`dmem`) memory interfaces
- ** Modules**:
  - `risc16_top.v` – Top-level core datapath, PC update logic, and memory interface
  - `control_unit.v` – Main instruction decoder and control signal generator
  - `regfile.v` – 8 × 16-bit general-purpose register file (dual-read, single-write)
  - `alu.v` – 16-bit Arithmetic Logic Unit (`ADD`, `SUB`, `AND`, `OR`, `XOR`, `SLT`, `SLL`, `SRL`)
  - `imm_gen.v` – Sign/immediate extension unit for I-type, memory, branch, and jump instructions
- **Supported Instructions**:
  - **R-Type** (`ADD`, `SUB`, `AND`, `OR`, `XOR`, `SLT`, `SLL`, `SRL`)
  - **I-Type** (`ADDI`, `ANDI`, `ORI`)
  - **Memory** (`LW`, `SW`)
  - **Control Flow** (`BEQ`, `BNE`, `J`, `HALT`)

## Tools & Technology

- **HDL & Verification**: Verilog HDL, Cadence Xcelium (`tb_smoke.v`)
- **Logic Synthesis**: Cadence Genus Synthesis Solution
- **Logic Equivalence Checking**: Cadence Conformal LEC
- **Static Timing Analysis**: Cadence Tempus Timing Signoff Solution
- **Physical Design (P&R to GDSII)**: Cadence Innovus Implementation System
- **Technology Node**: Cadence 90nm Generic Standard Cell Library (`gsclib090`, `VDD = 0.9V`)

## Implementation & Signoff Summary (`risc16_top` @ 200 MHz / 5.0 ns)

| Metric | Synthesis (Genus) | Post-Route Signoff (Innovus) |
| :--- | :--- | :--- |
| **Target Clock Period** | 5.0 ns (200 MHz) | 5.0 ns (200 MHz) |
| **Instance Count** | 961 (128 seq / 833 comb) | 993 |
| **Total Cell Area** | 6,840.86 µm² | 7,288.19 µm² |
| **Worst Setup Slack (`slow_view`)** | +0.086 ns (MET) | +0.102 ns (MET) |
| **Total Power (`slow_view`)** | — | 1.350 mW |
| **DRC Violations** | — | 0 |
| **Connectivity Violations** | — | 0 |

## Repository Structure

```text
Pipelined_RISC-V_Processor_RTL_to_GDSII/
│
├── rtl/                        # Behavioral Verilog RTL source modules
│   ├── alu.v
│   ├── control_unit.v
│   ├── imm_gen.v
│   ├── regfile.v
│   └── risc16_top.v
├── testbench/                  # Functional simulation testbenches
│   └── tb_smoke.v
├── constraints/                # Synopsys Design Constraints (SDC)
│   └── risc16_top.sdc
├── netlist/                    # Synthesized gate-level Verilog netlists
│   ├── risc16_top_ti_netlist.v # Generic netlist
│   ├── risc16_top_tm_netlist.v # Technology-mapped netlist
│   └── risc16_top_netlist.v    # Final optimized netlist
├── scripts/                    # Cadence EDA Tcl automation scripts
│   ├── genus.tcl               # Logic synthesis script
│   ├── lec.tcl                 # Formal equivalence check script
│   ├── tempus.tcl              # Static timing analysis script
│   ├── innovus.tcl             # Floorplan, placement, CTS, & routing script
│   ├── reports.tcl             # Post-route signoff reporting script
│   └── streamout.tcl           # GDSII stream-out script
├── reports/                    # PPA, timing, and verification reports
│   ├── synthesis/              # Genus area, gates, power, QoR, & timing reports
│   ├── sta/                    # Tempus setup, hold, & design check reports
│   └── physical_design/        # Innovus final area, power, timing, CTS, DRC, & connectivity
└── gdsII/                      # Final layout outputs
    ├── risc16.gds              # Final merged GDSII layout
    └── streamOut.map           # Layer mapping file
```

## Author

**Viswaj Mosangi**  
Electronics Engineering | VLSI
