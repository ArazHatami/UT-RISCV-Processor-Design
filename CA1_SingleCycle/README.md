# Single-Cycle RISC-V Processor (RV32I Subset)

A 32-bit **Single-Cycle RISC-V** processor implemented in Verilog HDL (`CA1_SingleCycle`). Every instruction fetches, decodes, executes, accesses memory, and writes back within a single clock cycle (`CPI = 1`).

---

## Architecture Overview

- **Microarchitecture:** Classic single-cycle Harvard architecture with separate Instruction Memory (`InstMemory`) and Data Memory (`DataMemory`).
- **Top-Level Variants:**
  - `SingleCycleProcessor` (`src/SingleCycle.v`) — Self-contained top module instantiating the core, `InstMemory`, and `DataMemory` (driven by `tb/TB.v`).
  - `Processor_Top` + `RISC_V` (`src/Top.v`, `src/RISC_V.v`) — Decoupled CPU core and external memory wrapper (driven by `tb/TB_top.v`).
- **Datapath Components:**
  - `PC_BLOCk`: 32-bit Program Counter register with asynchronous active-high reset (`rst`).
  - `RegFile`: 32 × 32-bit general-purpose register file (`x0` hardwired to `0`), combinational dual-port read, synchronous write on `posedge clk`.
  - `IM_EXT`: Immediate sign-extension unit supporting I-type (`2'b00`), S-type (`2'b01`), J-type (`2'b10`), and B-type (`2'b11`) formats.
  - `ALU`: Signed 32-bit ALU supporting `ADD`, `SUB`, `AND`, `OR`, `XOR`, and `SLT`, producing `zero` and `slt_out` (`Lt`) status flags.
- **Control Mechanism:** Two-level combinational control (`controller` = `Main_Controller` + `ALU_Controller`) generating datapath mux selects (`ImmSrc`, `ALUSrc`, `ResultSrc`, `Srd`, `RO`, `PCSrc`), write enables (`RegWrite`, `MemWrite`), and `ALUop`.

### Diagrams

![Single-Cycle Datapath](docs/Datapath.jpeg)

![Controller Block Diagram](docs/Controller_Diagram.png)

---

## Supported RISC-V Instructions

Decoded in `src/main_controller.v` and `src/ALU_controller.v`:

| Instruction Format | Opcode | Instructions | Control / Notes |
| :--- | :--- | :--- | :--- |
| **R-type** | `7'b0110011` | `add`, `sub`, `and`, `or`, `slt` | `ALUopSel = 2'b11`, `RegWrite = 1` |
| **I-type (ALU)** | `7'b0010011` | `addi`, `xori`, `ori`, `slti` | `ALUopSel = 2'b10`, `ALUSrc = 1`, `RegWrite = 1` |
| **I-type (Load)** | `7'b0000011` | `lw` | `ALUSrc = 1`, `ResultSrc = 1`, `RegWrite = 1` |
| **I-type (Jump)** | `7'b1100111` | `jalr` | `ALUSrc = 1`, `Srd = 1` (`PC+4` link), `RO = 1`, `PCSrc = 1` |
| **S-type (Store)** | `7'b0100011` | `sw` | `ImmSrc = 2'b01`, `ALUSrc = 1`, `MemWrite = 1` |
| **B-type (Branch)** | `7'b1100011` | `beq`, `bne`, `blt`, `bge` | `ImmSrc = 2'b11`, `ALUopSel = 2'b01`, `PCSrc` from `Zero`/`Lt` |
| **J-type (Jump)** | `7'b1101111` | `jal` | `ImmSrc = 2'b10`, `Srd = 1` (`PC+4` link), `PCSrc = 1` |
| **U-type** | — | *Not implemented* | Not decoded in this RV32I subset |

---

## Module Hierarchy & Directory Structure

```text
CA1_SingleCycle/
├── src/
│   ├── SingleCycle.v      # Self-contained top module (SingleCycleProcessor)
│   ├── Top.v              # Decoupled memory + CPU top wrapper (Processor_Top)
│   ├── RISC_V.v           # Decoupled single-cycle CPU core (RISC_V)
│   ├── SigCont.v          # Top-level controller wrapper (controller)
│   ├── main_controller.v  # Opcode & branch condition decoder (Main_Controller)
│   ├── ALU_controller.v   # ALU operation decoder (ALU_Controller)
│   ├── ALU.v              # 32-bit signed ALU with Zero & SLT flags
│   ├── RegFile.v          # 32x32 Register File (x0 hardwired to 0)
│   ├── ImmExt.v           # Immediate sign-extender (IM_EXT)
│   ├── PC.v               # Program Counter register (PC_BLOCk)
│   ├── Mux32bit.v         # 32-bit 2-to-1 multiplexer (MUX_32bit)
│   ├── InstMem.v          # 256x32 Instruction Memory (loads tb/program.mem)
│   └── DataMem.v          # 64x32 Data Memory (loads tb/data.mem)
├── tb/
│   ├── TB.v               # Primary testbench (tb_SingleCycleCPU)
│   ├── TB_top.v           # Wrapper testbench (tb_Top)
│   ├── program.mem        # Default instruction memory hex image (array sort)
│   ├── data.mem           # Initial data memory hex image
│   └── test.mem           # Additional instruction test vector
├── docs/
│   ├── Controller.pdf     # Controller specification & signal table
│   ├── Controller_Diagram.png
│   └── Datapath.jpeg
├── Makefile               # Automation for Icarus Verilog & ModelSim
└── run.do                 # ModelSim batch/GUI simulation script
```

---

## How to Simulate

Run all commands from the `CA1_SingleCycle/` directory so relative `$readmemh("tb/...")` paths resolve properly.

### Option 1: ModelSim / QuestaSim

**Batch mode (CLI):**
```bash
vsim -c -do "do run.do; quit -f"
# Or via Makefile:
make modelsim
```

**GUI mode (with waveforms):**
1. Open ModelSim and change directory (`File -> Change Directory...`) to `CA1_SingleCycle/`.
2. In the Transcript window, run:
   ```tcl
   do run.do
   ```

To simulate the decoupled wrapper (`Processor_Top`), run:
```bash
vsim -c -do "vlib work; vlog src/*.v tb/*.v; vsim -voptargs=+acc work.tb_Top; run -all; quit -f"
```

### Option 2: Icarus Verilog (`iverilog` + `vvp`)

```bash
# Primary testbench (tb_SingleCycleCPU)
make sim
# Or manually:
iverilog -g2012 -s tb_SingleCycleCPU -o sim.vvp src/*.v tb/*.v
vvp sim.vvp

# Decoupled wrapper testbench (tb_Top)
make sim-top
```
