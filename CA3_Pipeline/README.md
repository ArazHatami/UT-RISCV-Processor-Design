# 5-Stage Pipelined RISC-V Processor (RV32I Subset)

A 32-bit **5-Stage Pipelined RISC-V** processor implemented in Verilog HDL (`CA3_Pipeline`) with full **data forwarding**, **load-use hazard stalling**, and **control-hazard pipeline flushing**.

---

## Architecture Overview

- **Microarchitecture:** 5-stage classic RISC pipeline (`PipelineProcessor` in `src/Pipeline.v`) separated by pipeline registers across **IF → ID → EX → MEM → WB** (`Ideal CPI = 1.0`):
  1. **IF (Instruction Fetch):** `PC_BLOCk` (with active-low stall input `PC_en`), `InstMemory` (`tb/program.mem`), `PC + 4` adder, and `npc` mux controlled by EX-stage `PCSrc`.
  2. **ID (Instruction Decode):** `IF/ID` registers (`register_en_clr` supporting `FD_en` stall and `FD_clr` flush), `RegFile` (writes on **`negedge clk`** so WB writes are visible to ID reads in the same clock cycle), `IM_EXT`, and combinational `controller`.
  3. **EX (Execute):** `ID/EX` registers (`register_clr` supporting `DE_clr` synchronous clear), 3-to-1 forwarding muxes (`MUX_32bit_3in`) for ALU operands A and B, `ALU`, branch/jump target adder (`PC_E + ImmExt_E`), and branch condition evaluator (`PCSrc_from_func3` using `Zero`/`Lt`).
  4. **MEM (Memory Access):** `EX/MEM` registers (`register`, `register_1bit`) and `DataMemory` (64 × 32-bit words, initialized to zero and populated at runtime by `sw`).
  5. **WB (Write Back):** `MEM/WB` registers (`register`, `register_1bit`) and writeback muxes (`ResultSrc_W` for ALU vs. Memory, `Srd_W` for `PC4_W` link on `jal`/`jalr`).

### Hazard Handling (`HazardUnit` in `src/HazardDetection.v`)

- **Data Forwarding (`ForwardAE`, `ForwardBE`):**
  - `2'b10` (EX/MEM → EX): Forwards `ALU_o_M` when `RegWriteM && (RdM != 0) && (RdM == Rs1E/Rs2E)`.
  - `2'b01` (MEM/WB → EX): Forwards `S_Mem_MUX` when `RegWriteW && (RdW != 0) && (RdW == Rs1E/Rs2E)` and not already forwarded from MEM.
- **Load-Use Stall (`StallF`, `StallD`, `FlushE`):**
  - Detects `ResultSrcE && (RdE != 0) && ((RdE == Rs1D) || (RdE == Rs2D))`.
  - Freezes `PC` (`PC_en`) and `IF/ID` (`FD_en`) for 1 cycle while clearing `ID/EX` (`DE_clr`) to inject a `NOP` bubble.
- **Control Hazard Flush (`FlushD`, `FlushE`):**
  - Branch/jump decisions resolve in **EX** (`PCSrcE_valid`), asserting `FD_clr` and `DE_clr` to squash the two speculatively fetched instructions when a branch or jump is taken.

---

## Supported RISC-V Instructions

Decoded in `src/main_controller.v`, `src/ALU_controller.v`, and EX-stage branch logic in `src/Pipeline.v`:

| Instruction Format | Opcode | Instructions | Pipeline Notes |
| :--- | :--- | :--- | :--- |
| **R-type** | `7'b0110011` | `add`, `sub`, `and`, `or`, `slt` | Full MEM→EX and WB→EX forwarding |
| **I-type (ALU)** | `7'b0010011` | `addi`, `xori`, `ori`, `slti` | `ALUSrc_E = 1`, `ALUopSel = 2'b10` |
| **I-type (Load)** | `7'b0000011` | `lw` | 1-cycle stall on immediate dependent consumer |
| **I-type (Jump)** | `7'b1100111` | `jalr` | Target resolved in EX; flushes IF/ID & ID/EX |
| **S-type (Store)** | `7'b0100011` | `sw` | Store data forwarded in EX before MEM write |
| **B-type (Branch)** | `7'b1100011` | `beq`, `bne`, `blt`, `bge` | Condition evaluated in EX (`use_zero_lt_E`); 2-cycle taken flush |
| **J-type (Jump)** | `7'b1101111` | `jal` | Target & link `PC+4`; flushes IF/ID & ID/EX |
| **U-type** | — | *Not implemented* | Not decoded in this RV32I subset |

---

## Module Hierarchy & Directory Structure

```text
CA3_Pipeline/
├── src/
│   ├── Pipeline.v         # 5-stage pipelined processor top (PipelineProcessor)
│   ├── HazardDetection.v  # Forwarding, load-use stall & branch flush logic (HazardUnit)
│   ├── SigCont.v          # Top-level controller wrapper (controller)
│   ├── main_controller.v  # Opcode decoder (Main_Controller)
│   ├── ALU_controller.v   # ALU operation decoder (ALU_Controller)
│   ├── ALU.v              # 32-bit signed ALU with Zero & SLT flags
│   ├── RegFile.v          # 32x32 Register File (negedge write, x0 = 0)
│   ├── ImmExt.v           # Immediate sign-extender (IM_EXT)
│   ├── PC.v               # Stallable Program Counter register (PC_BLOCk)
│   ├── register.v         # Pipeline registers: 32-bit (register), 1-bit (register_1bit)
│   ├── register_clr.v     # Flushable ID/EX registers (32-bit, 3-bit, 1-bit)
│   ├── register_en_clr.v  # Stallable & flushable IF/ID register (register_en_clr)
│   ├── Mux32bit.v         # 32-bit 2-to-1 multiplexer (MUX_32bit)
│   ├── Mux32_3in.v        # 32-bit 3-to-1 forwarding multiplexer (MUX_32bit_3in)
│   ├── InstMem.v          # 256x32 Instruction Memory (loads tb/program.mem)
│   └── DataMem.v          # 64x32 Data Memory (zero-initialized)
├── tb/
│   ├── TB.v               # Testbench (tb_PipelineCPU)
│   ├── program.mem        # Default instruction memory hex image (array sort)
│   └── test.mem           # Instruction test vector covering ALU, hazards & branches
├── docs/
│   └── Report_CA3.PDF     # Project report & pipeline hazard analysis
├── Makefile               # Automation for Icarus Verilog & ModelSim
└── run.do                 # ModelSim batch/GUI simulation script
```

---

## How to Simulate

Run all commands from the `CA3_Pipeline/` directory so `$readmemh("tb/program.mem", mem)` resolves properly.

### Option 1: ModelSim / QuestaSim

**Batch mode (CLI):**
```bash
vsim -c -do "do run.do; quit -f"
# Or via Makefile:
make modelsim
```

**GUI mode (with waveforms):**
1. Open ModelSim and change directory (`File -> Change Directory...`) to `CA3_Pipeline/`.
2. In the Transcript window, run:
   ```tcl
   do run.do
   ```

### Option 2: Icarus Verilog (`iverilog` + `vvp`)

```bash
make sim
# Or manually:
iverilog -g2012 -s tb_PipelineCPU -o sim.vvp src/*.v tb/*.v
vvp sim.vvp
```
