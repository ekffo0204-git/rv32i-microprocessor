# RV32I 5-Stage Pipelined Processor

A technology-independent and fully synthesizable 32-bit RISC-V processor based on the **RV32I instruction set architecture**.

This project implements a **5-stage pipelined processor**, integrates it into an **Avalon Memory-Mapped (Avalon-MM) SoC**, and validates its operation through a four-stage verification flow:

**Instruction Set Simulator → RTL Simulation → SoC Integration → FPGA Implementation**

The processor was implemented and demonstrated on an **Intel DE10-Lite FPGA board**.

---

## Project Overview

The processor supports **37 of the 40 RV32I instructions**, excluding:

- `ECALL`
- `EBREAK`
- `FENCE`

`ECALL` and `EBREAK` require an execution or debugging environment, while `FENCE` is related to memory-ordering requirements. These instructions were therefore excluded from the scope of this educational integer processor.

The processor uses a **Harvard architecture**, with separate instruction and data memories, and is organized as a conventional 5-stage pipeline:

1. **IF** — Instruction Fetch
2. **ID** — Instruction Decode
3. **EX** — Execute
4. **MEM** — Memory Access
5. **WB** — Write Back

---

## Key Features

- 32-bit RISC-V processor based on RV32I
- Support for 37 RV32I instructions
- 5-stage pipeline: IF, ID, EX, MEM, and WB
- Harvard architecture with separate instruction and data memories
- Fully synthesizable Verilog HDL implementation
- Technology-independent processor core
- Data forwarding from the MEM and WB stages
- Load-use and branch-related stall handling
- Static not-taken branch prediction
- Pipeline flushing after a branch misprediction
- Byte, half-word, and word load/store operations
- Avalon-MM wrapper for SoC integration
- Intel Quartus Platform Designer integration
- FPGA implementation on the Intel DE10-Lite board

---

## Microarchitecture

### Pipeline

```text
+---------+     +---------+     +---------+     +---------+     +---------+
|   IF    | --> |   ID    | --> |   EX    | --> |   MEM   | --> |   WB    |
| Fetch   |     | Decode  |     | Execute |     | Memory  |     | Write   |
+---------+     +---------+     +---------+     +---------+     +---------+
```

Pipeline registers are placed between the stages:

- IF/ID
- ID/EX
- EX/MEM
- MEM/WB

The processor uses separate program memory and data memory interfaces to avoid structural hazards between instruction fetches and data accesses.

### Hazard Handling

Data hazards are handled primarily through **forwarding**.

The forwarding paths include:

- MEM-to-EX forwarding
- WB-to-EX forwarding
- WB-to-ID forwarding
- Branch operand forwarding

When forwarding alone cannot resolve a dependency, the hazard detection unit inserts a pipeline stall.

The implemented stall cases include:

1. A load-use dependency
2. A branch in the ID stage depending on an EX-stage ALU result
3. A branch in the ID stage depending on data being loaded from memory

During a stall, the processor prevents the PC and IF/ID pipeline register from advancing and inserts a NOP into the following pipeline stage.

### Branch Handling

Conditional branches use a **static not-taken prediction policy**.

The processor continues fetching sequential instructions while the branch condition is evaluated. If the branch is taken, the incorrectly fetched instruction is flushed and the PC is redirected to the branch target.

`JAL` and `JALR` update the PC using the corresponding target-address calculation logic.

---

## Supported Instructions

| Category | Instructions |
|---|---|
| Register-register | `ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR`, `AND` |
| Immediate | `ADDI`, `SLLI`, `SLTI`, `SLTIU`, `XORI`, `ORI`, `ANDI`, `SRLI`, `SRAI` |
| Load | `LB`, `LH`, `LW`, `LBU`, `LHU` |
| Store | `SB`, `SH`, `SW` |
| Branch | `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU` |
| Jump | `JAL`, `JALR` |
| Upper immediate | `LUI`, `AUIPC` |

The load/store datapath supports byte-enable generation and little-endian byte, half-word, and word accesses.

---

## Verification Flow

The design was verified using the following four-stage process:

### 1. Instruction Set Simulator

A C-based Instruction Set Simulator was developed as a sequential reference model for the supported RV32I instructions.

The ISS executes the same test programs used for RTL verification and produces the expected architectural register and memory states.

### 2. ModelSim RTL Simulation

The Verilog RTL was simulated using ModelSim.

Assembly and C test programs generated with a RISC-V toolchain were used as test vectors. The final register and memory states from the RTL simulation were compared with the results of the ISS.

The test programs include:

- Arithmetic operations
- Load and store operations
- Conditional branches
- Jump instructions
- Data forwarding cases
- Pipeline hazard corner cases
- Loops
- Recursive function calls
- GCD, prime-number, and factorial programs

A recursive program that calculates the sum from 1 to 100 was also used to verify control flow, stack operations, and data dependencies.

### 3. Avalon-MM SoC Integration

The processor's SRAM-style interfaces were converted to Avalon-MM interfaces using a custom wrapper and glue logic.

The SoC was constructed in **Intel Quartus Platform Designer** with:

- RV32I processor wrapper
- 4 KB instruction on-chip memory
- 4 KB data on-chip memory
- Parallel I/O peripherals
- Quartus-generated system interconnect

The instruction memory interface is read-only, while the data memory interface supports both reads and writes.

Memory-mapped chip-select signals are generated by the Quartus system interconnect. Therefore, the internal address decoder used in the standalone RTL version was removed from the SoC version.

### 4. DE10-Lite FPGA Verification

The integrated SoC was synthesized and implemented on an **Intel DE10-Lite FPGA board**.

Test programs were initialized in on-chip memory using Memory Initialization Files and executed on the physical hardware.

---

## FPGA Implementation Results

The following results were reported for the DE10-Lite SoC implementation:

| Metric | Result |
|---|---:|
| Logic elements | 3,749 / 49,760 |
| Logic utilization | Approximately 7% |
| Memory bits | 65,536 / 1,677,312 |
| Memory utilization | Approximately 4% |
| Fmax at slow 1200 mV, 85°C | 65.72 MHz |
| Fmax at slow 1200 mV, 0°C | 133.78 MHz |

---

## FPGA Demonstrations

### Real-Time Timer

The timer application calculates time in milliseconds and displays the resulting minute, second, and millisecond values through memory-mapped seven-segment display peripherals.

### Morse Code Signaler

The Morse code demonstration supports letters `A`–`Z` and digits `0`–`9`.

The target text is displayed using the six seven-segment displays, while the board LEDs output the corresponding dots and dashes. The demonstration program displays the text **“RISC-V”** and generates its Morse code sequence.

---

## Repository Structure

```text
.
├── rtl-design1/          # Standalone processor RTL and ModelSim testbench
├── rtl-design2/          # Updated processor RTL and verification files
├── iss/
│   └── ISS.c             # C-based RV32I instruction set simulator
├── test-vectors/         # Assembly and C verification programs
├── soc/
│   ├── top/              # Quartus and Platform Designer project files
│   ├── submodules/       # Generated SoC and interconnect modules
│   └── project-source/   # Processor, wrapper, and board-level RTL
├── fpga/                 # DE10-Lite implementation files
└── demo/
    ├── clock.c           # Real-time timer application
    └── morse.c           # Morse code signaler application
```

> The directory names may be adjusted when the source files are reorganized for the public repository.

---

## Main RTL Modules

| Module | Description |
|---|---|
| `Top.v` / `Core.v` | Integrates the processor pipeline |
| `IF_stage.v` | Program counter, instruction fetch, and target-PC selection |
| `ID_stage.v` | Instruction decode, control generation, register file, branch handling, and hazard detection |
| `EX_stage.v` | ALU, operand selection, forwarding, and byte-enable generation |
| `MEM_stage.v` | Data-memory access and MEM/WB pipeline register |
| `WB_stage.v` | Selects the value written back to the register file |
| `SRAM.v` | Standalone instruction/data memory model |
| `Wrapper.v` | Converts the processor memory interfaces to Avalon-MM |
| `glue.v` | Generates Avalon-MM control signals |
| `tb_Topmodule.v` | ModelSim RTL testbench |

---

## Tools

The project uses the following tools:

- Verilog HDL
- C
- ModelSim
- Intel Quartus Prime
- Intel Quartus Platform Designer
- RISC-V GNU toolchain
- Intel DE10-Lite FPGA board

---

## Design Scope

This processor was developed as an educational RV32I soft core focused on:

- Understanding the operation of a pipelined processor
- Implementing hazard detection and forwarding logic
- Verifying architectural correctness against a software reference model
- Integrating a custom processor into an Avalon-MM SoC
- Demonstrating the complete design on an FPGA board

The current implementation does not include:

- `ECALL`
- `EBREAK`
- `FENCE`
- Privileged architecture support
- Interrupt or exception handling
- Dynamic branch prediction
- Cache memories
