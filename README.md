# RISC-V Processor Design Portfolio (Verilog HDL)

A progressive series of three 32-bit **RISC-V (RV32I subset)** processor microarchitectures designed and verified in Verilog HDL for the **Computer Architecture** course at the **University of Tehran**.

The repository traces the complete hardware design evolution from a baseline **Single-Cycle** core to a resource-shared **Multi-Cycle FSM** core, culminating in a **5-Stage Pipelined** processor with full data forwarding and hazard control.

---

## Microarchitecture Comparison

| Feature | [`CA1_SingleCycle`](CA1_SingleCycle/README.md) | [`CA2_MultiCycle`](CA2_MultiCycle/README.md) | [`CA3_Pipeline`](CA3_Pipeline/README.md) |
| :--- | :--- | :--- | :--- |
| **Microarchitecture** | Single-Cycle (Harvard) | Multi-Cycle (Von Neumann) | 5-Stage Pipelined (`IF`, `ID`, `EX`, `MEM`, `WB`) |
| **CPI** | Fixed `1.0` | Variable `3` – `5` (`B`: 3, `R`/`I`/`sw`: 4, `lw`/`jal`/`jalr`: 5) | Ideal `1.0` (+1 stall on load-use, +2 flush on taken branch/jump) |
| **Pipeline Stages** | 1 (combinational datapath) | 1 shared datapath across 3–5 states | 5 stages (`IF/ID`, `ID/EX`, `EX/MEM`, `MEM/WB` registers) |
| **Memory Architecture** | Separate `InstMemory` & `DataMemory` | Unified `DataMemory` (instructions + data) | Separate `InstMemory` & `DataMemory` |
| **Control Mechanism** | Combinational `Main_Controller` + `ALU_Controller` | 18-state FSM (`Main_Controller`) + `ALU_Controller` | Combinational decode propagated via pipeline control registers |
| **Hazard Handling** | None needed (1 instr/cycle) | None needed (sequential FSM states) | `HazardUnit`: MEM→EX & WB→EX forwarding, load-use stall, EX-stage branch flush |
| **Register File Write** | `posedge clk` | `posedge clk` | `negedge clk` (avoids WB/ID structural read-after-write hazard) |
| **Supported Instructions** | `add`, `sub`, `and`, `or`, `slt`, `addi`, `xori`, `ori`, `slti`, `lw`, `sw`, `beq`, `bne`, `blt`, `bge`, `jal`, `jalr` | `add`, `sub`, `and`, `or`, `xor`, `slt`, `addi`, `xori`, `ori`, `slti`, `lw`, `sw`, `beq`, `bne`, `blt`, `bge`, `jal`, `jalr` | `add`, `sub`, `and`, `or`, `slt`, `addi`, `xori`, `ori`, `slti`, `lw`, `sw`, `beq`, `bne`, `blt`, `bge`, `jal`, `jalr` |

---

## Repository Structure

Each project follows a standardized hardware project layout (`src/`, `tb/`, `docs/`, `Makefile`, `run.do`):

```text
Computer_Architecture/
├── CA1_SingleCycle/       # Single-Cycle RV32I Processor + datapath/controller diagrams
│   ├── src/               # Synthesizable Verilog RTL modules
│   ├── tb/                # Testbenches (TB.v, TB_top.v) & .mem hex programs
│   ├── docs/              # Datapath.jpeg, Controller_Diagram.png, Controller.pdf
│   ├── Makefile           # Icarus Verilog & ModelSim CLI automation
│   └── run.do             # ModelSim Tcl simulation script
├── CA2_MultiCycle/        # Multi-Cycle FSM RV32I Processor + unified memory
│   ├── src/
│   ├── tb/
│   ├── docs/              # Report_CA2.PDF
│   ├── Makefile
│   └── run.do
├── CA3_Pipeline/          # 5-Stage Pipelined RV32I Processor + HazardUnit
│   ├── src/
│   ├── tb/
│   ├── docs/              # Report_CA3.PDF
│   ├── Makefile
│   └── run.do
├── .gitignore             # Excludes ModelSim, Icarus Verilog, and Quartus artifacts
└── README.md              # Portfolio overview & architecture comparison
```

---

## Quick Start (Simulation)

Navigate into any project directory (e.g., `CA3_Pipeline/`) before running simulation so relative `.mem` file paths resolve correctly:

```bash
# Using ModelSim (CLI batch mode)
cd CA3_Pipeline
vsim -c -do "do run.do; quit -f"

# Using Icarus Verilog (via Makefile)
cd CA3_Pipeline
make sim
```

For GUI waveform inspection in ModelSim, launch ModelSim, set the working directory to the desired project folder, and execute `do run.do` in the Transcript console.
