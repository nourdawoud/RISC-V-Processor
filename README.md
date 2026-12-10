# Single-Cycle RISC-V Processor

## Project Overview

This project implements and simulates a 64-bit single-cycle RISC-V processor using Verilog HDL. The design follows the single-cycle datapath taught in the course and is intended for simulation only; FPGA deployment is not required.

The team has four members. Tasks 1–4 are individual responsibilities, while Task 5 (instruction memory, data memory, and top-level integration) is shared by all team members.

## Tools

- Verilog HDL
- AMD Vivado Design Suite or Intel Quartus Prime Lite Edition
- A RISC-V assembler or another tool that generates machine code

The selected HDL tool is used for design and simulation only.

## Required Processor

The required processor uses a single-cycle datapath. The Main Control Unit and ALU Control Unit are combined into one Control Unit.

### Required instruction categories

| Category | Instructions |
|---|---|
| R-type arithmetic and logic | `add`, `sub`, `and`, `or`, `xor`, `sll`, `srl` |
| I-type arithmetic and logic | `addi`, `andi`, `ori`, `xori` |
| Immediate shifts | `slli`, `srli` |
| 64-bit memory access | `ld`, `sd` |
| Branches | `beq`, `blt`, and the other branch instructions required by the project |

### Main components

- Program Counter and next-PC selection
- Instruction Memory
- Combined Control Unit
- 32 × 64-bit Register File
- Immediate Generator
- ALU
- Data Memory
- Branch target and branch decision logic
- Multiplexers and internal datapath connections

The Register File must have two asynchronous read ports, one synchronous write port, and a hard-wired zero register (`x0`).

## Individual Task Assignment

Each member is responsible for one of Tasks 1–4 and must provide a Verilog implementation, an explanation, and an individual testbench.

| Task | Responsible member | Responsibility |
|---|---|---|
| Task 1 | Habiba | ALU and arithmetic/logic design |
| Task 2 | Ahmed Abosdeira | Main Control Unit and ALU Control Unit combined |
| Task 3 | Tarek | Register File and Immediate Generator |
| Task 4 | Nour | Program Counter, Branch Logic, and PC Update |
| Task 5 | All members | Instruction Memory, Data Memory, and top-level CPU integration |

Additional team responsibilities recorded in the team allocation:
- Habiba: IEEE-format report
- Nour: project presentation
- All members: final integration, testing, debugging, and documentation

## Task 4 — Program Counter, Branch Logic, and PC Update

Task 4 implements the components responsible for instruction sequencing.

Required components:
- PC register, updated on each active clock edge
- PC + 4 calculation
- Branch target calculation
- Branch decision logic
- Next-PC multiplexer
- Correct branch handling

Individual deliverables:
- `src/PC.v`
- `src/BranchLogic.v`
- `testbench/PC_BranchLogic_tb.v`
- Simulation results and waveforms
- A clear explanation of the implementation

The single-cycle next-PC path selects between:
- `PC + 4` when the instruction is not a taken branch
- `PC + branch_offset` when the branch is taken

The branch offset is supplied by the Immediate Generator. The current Immediate Generator in this repository produces the B-type immediate with bit 0 already zero, so the branch target adder must not shift it a second time.

### ALU and branch interface agreement

Use a 4-bit `ALUControl` signal with this operation encoding so the ALU and Control Unit can be integrated consistently:

| ALUControl | Operation |
|---|---|
| `0000` | AND |
| `0001` | OR |
| `0010` | ADD |
| `0011` | XOR |
| `0100` | SLL |
| `0101` | SRL |
| `0110` | SUB |
| `0111` | SLT (signed comparison) |
| `1000` | SLTU (unsigned comparison) |

The ALU interface must provide:
- `Result[63:0]`: the result of the selected ALU operation.
- `Zero`: 1 when `A == B`, otherwise 0.
- `Less`: 1 when signed `A < B`, otherwise 0.
- `LessUnsigned`: 1 when unsigned `A < B`, otherwise 0.

The three comparison flags are based on the current ALU operands `A` and `B`. The Branch Logic uses them with `funct3` as follows:

| funct3 | Branch instruction | Branch condition |
|---|---|---|
| `000` | BEQ | `Zero` |
| `001` | BNE | `~Zero` |
| `100` | BLT | `Less` |
| `101` | BGE | `~Less` |
| `110` | BLTU | `LessUnsigned` |
| `111` | BGEU | `~LessUnsigned` |

The Control Unit must assert `Branch` for branch instructions. The branch comparison interface and operation encoding in this section are the integration contract for the ALU, Control Unit, and Branch Logic.

## Shared Task 5 — Memories and CPU Integration

All four members work together on Task 5 after their individual modules have been implemented and tested.

The shared work includes:
- Preloaded Instruction Memory with word-aligned addressing
- Data Memory supporting `ld` and `sd`
- CPU top-level module
- Connections between the PC, instruction memory, control unit, register file, ALU, Immediate Generator, data memory, branch logic, and multiplexers
- Integrated testbench and full CPU simulation

## Testing and Verification

No test program is provided. Each team must write its own RISC-V test program, convert it to machine code, and load it into Instruction Memory.

Each student must also write an individual testbench for their assigned module.

The full CPU simulation must demonstrate:
- PC updates
- Instruction execution
- Register writes
- ALU outputs
- Memory reads and writes
- Branching

Keep simulation waveforms and document the results for the report and project discussion.

## Project Deliverables

### Individual work
- Verilog module(s) for the assigned task
- Explanation of the module's purpose and implementation
- Individual testbench
- Simulation results

### Group work
- Complete integrated CPU
- Instruction memory file containing the team's machine-code test program
- Simulation results and waveforms
- IEEE-format report
- 10–15 minute presentation

The IEEE report should include an introduction, datapath diagram, design methodology, control-unit truth table, module explanations, full simulation waveforms, and conclusion.

## Bonus Extension — Five-Stage Pipelined Processor

The course Lecture 9 introduces a five-stage pipelined datapath. This is kept separate from the required single-cycle processor so the bonus work does not change the required single-cycle implementation.

The five stages are:

1. IF — Instruction Fetch
2. ID — Instruction Decode and Register Read
3. EX — Execute or Address Calculation
4. MEM — Memory Access
5. WB — Write Back

Pipeline registers carry information from one stage to the next:

| Pipeline register | Between stages | Width shown in Lecture 9 |
|---|---|---:|
| IF/ID | IF and ID | 96 bits |
| ID/EX | ID and EX | 256 bits |
| EX/MEM | EX and MEM | 193 bits |
| MEM/WB | MEM and WB | 128 bits |

These are the widths shown for the lecture's illustrated datapath. The fields packed into each register must match the data and control signals used by the team's implementation.

Lecture 9 shows the IF/ID register carrying the 32-bit fetched instruction and the 64-bit PC address, for a total width of 96 bits. The Task 4 pipeline contribution therefore includes an IF/ID register that stores these two fields on the active clock edge.

The pipelined datapath also introduces hazards:
- Structural hazards
- Data hazards
- Control (branch) hazards

Lecture 9 discusses stalls, bubbles, forwarding, and branch handling. Any further pipeline control or hazard-management requirements should follow the instructor's specific bonus instructions.

### Task 4 pipeline file

- `src/pipeline/IF_ID_Register.v`
- `testbench/pipeline/IF_ID_Register_tb.v`

This register is part of the bonus pipeline extension only. It is not inserted into the required single-cycle datapath.

## Repository Structure

```text
RISC-V-Processor/
├── README.md
├── src/
│   ├── PC.v
│   ├── BranchLogic.v
│   ├── ImmediateGenerator.v
│   ├── RegisterFile.v
│   └── pipeline/
│       └── IF_ID_Register.v
├── testbench/
│   ├── PC_BranchLogic_tb.v
│   ├── ImmediateGenerator_tb.v
│   ├── RegisterFile_tb.v
│   └── pipeline/
│       └── IF_ID_Register_tb.v
├── docs/
└── memory/
    └── instructions.mem
```

The structure will grow as the remaining individual modules and the shared Task 5 components are added.

## Git Workflow

Work on the assigned feature branch:

`task-4-pc-branch`

Do not commit Task 4 changes to `main` or to another member's branch. Merge into the team branch only through the team's agreed review and integration process.
