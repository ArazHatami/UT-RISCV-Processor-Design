# Multi-Cycle RISC-V Processor (RV32I Subset)

A 32-bit **Multi-Cycle RISC-V** processor implemented in Verilog HDL (`CA2_MultiCycle`). Instructions execute across **3 to 5 clock cycles** using a Finite State Machine (FSM) controller and a **unified von Neumann memory** shared by instructions and data.

---

## Architecture Overview

- **Microarchitecture:** Multi-cycle processor (`Top` in `src/Top.v`) sharing a single ALU and a single unified memory (`DataMemory` in `src/DataMem.v`) across multiple cycles via intermediate architectural and non-architectural state registers:
  - `PC_BLOCk`: Enable-controlled Program Counter (`pc_en = PCSrc`).
  - `IR_reg` (`register_write_en`): Instruction Register written during Instruction Fetch (`IR_write`).
  - `OLD_reg` (`register_write_en`): Captures fetch-stage `PC` (`OLDPC_write`) for relative branch/jump target calculation.
  - `MDR_reg`, `A_reg`, `B_reg`, `ALU_OUT_reg` (`register_write`): Hold memory read data, register operands, and ALU output between cycles.
- **Shared ALU & Muxing:** 3-to-1 input multiplexers (`MUX_32bit_3i`) select ALU operand A (`PC_out`, `OLDPC_out`, or `A_REG_out`), ALU operand B (`B_REG_out`, `IMM_out`, or `4`), and writeback/address `ResultSrc` (`ALU_REG_out`, `ALU_out`, or `MDR_out`).
- **Control FSM (`Main_Controller` in `src/main_controller.v`):** 18-state Moore/Mealy FSM:
  - **Cycle 1 (`IF`):** Fetch instruction from unified memory (`AdrSrc = 0`) into `IR_reg`, save `PC` in `OLD_reg`, and compute `PC + 4`.
  - **Cycle 2 (`ID`):** Read `RegFile` into `A_reg`/`B_reg`, compute branch target `OLDPC + ImmExt` speculatively, and branch to the opcode-specific execution states.
  - **Instruction Cycle Counts (Variable CPI = 3–5):**
    - `beq` / `bne` / `blt` / `bge`: **3 cycles** (`IF -> ID -> B_C3`)
    - R-type (`add`, `sub`, `and`, `or`, `xor`, `slt`): **4 cycles** (`IF -> ID -> R_C3 -> R_C4`)
    - I-type ALU (`addi`, `xori`, `ori`, `slti`): **4 cycles** (`IF -> ID -> I_C3 -> I_C4`)
    - Store (`sw`): **4 cycles** (`IF -> ID -> Sw_C3 -> Sw_C4`)
    - Load (`lw`): **5 cycles** (`IF -> ID -> lw_C3 -> lw_C4 -> lw_C5`)
    - Jump (`jal`, `jalr`): **5 cycles** (`IF -> ID -> Jal_C3/Jalr_C3 -> C4 -> C5`)

---

## Supported RISC-V Instructions

Decoded in `src/main_controller.v` and `src/ALU_controller.v`:

| Instruction Format | Opcode | Instructions | Execution Latency |
| :--- | :--- | :--- | :--- |
| **R-type** | `7'b0110011` (`7'd51`) | `add`, `sub`, `and`, `or`, `xor`, `slt` | 4 cycles |
| **I-type (ALU)** | `7'b0010011` (`7'd19`) | `addi`, `xori`, `ori`, `slti` | 4 cycles |
| **I-type (Load)** | `7'b0000011` (`7'd3`) | `lw` | 5 cycles |
| **I-type (Jump)** | `7'b1100111` (`7'd103`) | `jalr` | 5 cycles |
| **S-type (Store)** | `7'b0100011` (`7'd35`) | `sw` | 4 cycles |
| **B-type (Branch)** | `7'b1100011` (`7'd99`) | `beq`, `bne`, `blt`, `bge` | 3 cycles |
| **J-type (Jump)** | `7'b1101111` (`7'd111`) | `jal` | 5 cycles |
| **U-type** | — | *Not implemented* | Not decoded in this RV32I subset |

---

## Module Hierarchy & Directory Structure

```text
CA2_MultiCycle/
├── src/
│   ├── Top.v                   # Top-level Multi-Cycle CPU + unified memory (Top)
│   ├── SigCont.v               # Controller wrapper (controller)
│   ├── main_controller.v       # 18-state FSM controller (Main_Controller)
│   ├── ALU_controller.v        # ALU operation decoder with branch override
│   ├── ALU.v                   # 32-bit signed ALU with Zero & SLT flags
│   ├── RegFile.v               # 32x32 Register File (x0 hardwired to 0)
│   ├── ImmExt.v                # Immediate sign-extender (IM_EXT)
│   ├── PC.v                    # Enable-controlled PC register (PC_BLOCk)
│   ├── Wr_register.v           # Write-enabled 32-bit register (IR, OLDPC)
│   ├── register_always_write.v # Unconditional 32-bit state register (MDR, A, B, ALUOut)
│   ├── Mux32bit.v              # 32-bit 2-to-1 multiplexer (MUX_32bit)
│   ├── MUX32bit_3i.v           # 32-bit 3-to-1 multiplexer (MUX_32bit_3i)
│   ├── DataMem.v               # Unified 257x32 instruction/data memory (loads tb/test.mem)
│   ├── InstMem.v               # Standalone Instruction Memory module (auxiliary)
│   └── next_state.v            # Standalone next-state decoder module (auxiliary)
├── tb/
│   ├── TB.v                    # Testbench (tb_MultiCycleCPU)
│   ├── test.mem                # Unified memory initialization image (active)
│   └── inst.mem                # Alternate instruction memory vector
├── docs/
│   └── Report_CA2.PDF          # Project report & timing/state analysis
├── Makefile                    # Automation for Icarus Verilog & ModelSim
└── run.do                      # ModelSim batch/GUI simulation script
```

---

## How to Simulate

Run all commands from the `CA2_MultiCycle/` directory so `$readmemh("tb/test.mem", mem)` resolves properly.

### Option 1: ModelSim / QuestaSim

**Batch mode (CLI):**
```bash
vsim -c -do "do run.do; quit -f"
# Or via Makefile:
make modelsim
```

**GUI mode (with waveforms):**
1. Open ModelSim and change directory (`File -> Change Directory...`) to `CA2_MultiCycle/`.
2. In the Transcript window, run:
   ```tcl
   do run.do
   ```

### Option 2: Icarus Verilog (`iverilog` + `vvp`)

```bash
make sim
# Or manually:
iverilog -g2012 -s tb_MultiCycleCPU -o sim.vvp src/*.v tb/*.v
vvp sim.vvp
```
