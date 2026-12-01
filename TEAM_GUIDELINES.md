# Single-Cycle RISC-V Processor

Nile University – ITCS School  
**CSC311 – Introduction to Computer Architecture**  
**Spring 2026**

---

# 1. General Instructions

Before starting any implementation, **all team members must**:

1. Read and understand the complete **Project Specifications PDF**.
2. Read and understand this **README.md**.
3. Understand the overall architecture of the **Single-Cycle RISC-V Processor**, not only their assigned task.
4. Follow the requirements and instruction set specified in the Project Specifications.
5. Understand how their assigned module interacts with the other CPU modules.
6. Implement their assigned module in **Verilog HDL**.
7. Create and run a **simple testbench** for their assigned module.
8. Make sure their implementation is compatible with the overall CPU architecture before the integration stage.
9. Keep the code clear, organized, and properly commented where necessary.
10. Communicate with the team before making any design decision that may affect another module.
11. All members will work on the **`main` branch**.
12. Create clear and meaningful commits after completing major parts of the work.
13. Keep important simulation results, waveforms, and screenshots during development.
14. Follow the project's **Academic Integrity** requirements. No Verilog code or complete designs may be copied from other groups or external sources.

### Required Tools

- **Vivado Design Suite** — simulation only
- **Verilog HDL**
- RISC-V assembler or online tool for generating machine code

---

# 2. Team Task Distribution

The project follows the five tasks defined in the Project Specifications.

| Task | Responsible Member | Responsibility |
|---|---|---|
| **Task 1** | **Habiba** | ALU & Arithmetic Logic Design |
| **Task 2** | **Ahmed Abosdeira** | Control Unit |
| **Task 3** | **Tarek** | Register File & Immediate Generator |
| **Task 4** | **Nour** | Program Counter, Branch Logic & PC Update |
| **Task 5** | **All Team Members** | Instruction Memory, Data Memory & Top-Level Integration |

### Additional Responsibilities

| Member | Additional Responsibility |
|---|---|
| **Habiba** | IEEE Report |
| **Nour** | Presentation |
| **All Team Members** | Final integration, testing, debugging, and documentation |

> **Important:** Task 5 is a shared responsibility. All four members will work together on the complete CPU integration after Tasks 1–4 are completed.

---

# 3. Project Overview

The goal of this project is to design, implement, and simulate a complete **Single-Cycle RISC-V Processor** using Verilog.

The processor must fetch, decode, execute, and verify RISC-V instructions using a single-cycle datapath.

The **Main Control Unit and ALU Control Unit are merged into one Control Unit**, as required by the project specification.

---

# 4. Required Instruction Set

The processor must support the following instruction categories:

### R-Type

- `add`
- `sub`
- `and`
- `or`
- `xor`
- `sll`
- `srl`

### I-Type Arithmetic

- `addi`
- `andi`
- `ori`
- `xori`

### Shift Immediate

- `slli`
- `srli`

### Memory Access

- `ld`
- `sd`

### Branching

- `beq`
- `blt`
- Other required branch instructions as specified by the project.

---

# 5. Task 1 — ALU & Arithmetic Logic Design

**Responsible:** Habiba

## Objective

Design and implement the **Arithmetic Logic Unit (ALU)** responsible for performing arithmetic, logical, and shift operations.

## Required Operations

The ALU must support:

- `add`
- `sub`
- `and`
- `or`
- `xor`
- `sll`
- `srl`

and other required operations according to the project specification.

## Responsibilities

Habiba is responsible for:

- Designing the ALU operation codes.
- Implementing the ALU in Verilog.
- Implementing all required arithmetic and logical operations.
- Implementing shift operations.
- Producing the correct ALU output.
- Ensuring the ALU can be correctly controlled by the Control Unit.
- Creating an individual ALU testbench.
- Testing all supported ALU operations.

## Deliverables

- `ALU.v`
- `ALU_tb.v`
- ALU simulation results/waveforms
- Explanation of the ALU design

## Additional Responsibility

Habiba is also responsible for preparing the **IEEE-format project report** after the final implementation and simulation results are available.

---

# 6. Task 2 — Control Unit

**Responsible:** Ahmed Abosdeira

## Objective

Design the **Control Unit**, which combines the Main Control Unit and ALU Control Unit into a single module.

## Required Control Signals

The Control Unit must generate:

- `RegWrite`
- `MemWrite`
- `MemRead`
- `ALUSrc`
- `MemToReg`
- `Branch`
- `ALUControl`

## Responsibilities

Ahmed is responsible for:

- Decoding the instruction opcode.
- Using `opcode`, `funct3`, and `funct7` where required.
- Building the control table for the required instructions.
- Generating all required control signals.
- Generating `ALUControl` directly inside the Control Unit.
- Supporting all required instruction categories.
- Creating a Control Unit testbench.
- Testing different instructions and verifying the generated control signals.

## Deliverables

- `ControlUnit.v`
- `ControlUnit_tb.v`
- Control truth table
- Control Unit simulation results/waveforms
- Explanation of the control logic

---

# 7. Task 3 — Register File & Immediate Generator

**Responsible:** Tarek

## Objective

Implement the **Register File** and **Immediate Generator**.

## A. Register File

The Register File must contain:

- 32 registers
- 64-bit registers
- `x0` always equal to `0`
- 2 read ports
- 1 write port
- Synchronous write
- Asynchronous read

## B. Immediate Generator

The Immediate Generator must correctly extract and sign-extend immediates for:

- `addi`
- `andi`
- `xori`
- `ori`
- `ld`
- `sd`
- `beq`
- Shift-immediate instructions

## Responsibilities

Tarek is responsible for:

- Implementing the Register File in Verilog.
- Ensuring `x0` always remains zero.
- Implementing asynchronous register reads.
- Implementing synchronous register writes.
- Implementing the Immediate Generator.
- Correctly handling the different immediate formats.
- Creating testbenches for the Register File and Immediate Generator.
- Testing register read/write operations.
- Testing all required immediate formats.

## Deliverables

- `RegisterFile.v`
- `ImmGen.v`
- `RegisterFile_tb.v`
- `ImmGen_tb.v`
- Simulation results/waveforms
- Explanation of the implemented modules

---

# 8. Task 4 — Program Counter, Branch Logic & PC Update

**Responsible:** Nour

## Objective

Implement the components responsible for instruction sequencing and updating the Program Counter.

## Required Components

- PC register
- PC + 4 logic
- Branch target calculation
- Branch decision logic
- Next-PC MUX
- Branch handling

## Responsibilities

Nour is responsible for:

- Implementing the PC register.
- Updating the PC every cycle.
- Implementing PC + 4.
- Calculating the branch target.
- Implementing branch decision logic.
- Implementing the next-PC selection logic.
- Supporting the required branch instructions.
- Creating a testbench for the PC and branch logic.
- Verifying correct sequential and branch execution.

## Deliverables

- `PC.v`
- `BranchLogic.v`
- Testbench for the PC/branch logic
- Simulation results/waveforms
- Explanation of the PC and branch design

## Additional Responsibility

Nour is responsible for preparing the **project presentation** after the IEEE report and final project results are completed.

---

# 9. Task 5 — Instruction Memory, Data Memory & Top-Level Integration

**Responsible:** All Team Members

> This task is shared by the entire team.

Task 5 starts after the individual Tasks 1–4 have been implemented and tested.

## A. Instruction Memory

The team will implement:

- Preloaded instruction memory
- Word-aligned addressing
- Loading instructions from the project memory file

## B. Data Memory

The team will implement:

- `ld`
- `sd`
- Word-addressed RAM according to the project specification

## C. CPU Top-Level Integration

The team will integrate:

- PC
- Instruction Memory
- Control Unit
- Register File
- ALU
- Immediate Generator
- Data Memory
- Branch Logic
- All MUXes
- All internal connections and wires

## Responsibilities

All team members will work together to:

1. Connect all individual modules.
2. Resolve interface and connection issues.
3. Implement the top-level `CPU`.
4. Load the instruction memory.
5. Run the complete RISC-V program.
6. Verify instruction execution.
7. Debug the complete processor.
8. Run the full CPU simulation.
9. Collect final simulation waveforms.

## Deliverables

- `InstructionMemory.v`
- `DataMemory.v`
- `CPU.v`
- `memory/instructions.mem`
- `CPU_tb.v`
- Full CPU simulation
- Final waveforms
- Final integration results

---

# 10. Project Workflow

The team will follow this workflow:

```text
Read Project Specification
          ↓
Read README
          ↓
Understand Complete CPU Architecture
          ↓
      Individual Tasks
   ┌──────┼──────┬──────┐
   ↓      ↓      ↓      ↓
 Task 1 Task 2 Task 3 Task 4
   ↓      ↓      ↓      ↓
 Individual Testing
   └──────┼──────┴──────┘
          ↓
 Task 5 — Full Integration
          ↓
    Full CPU Simulation
          ↓
       Debugging
          ↓
 Final Waveforms & Results
          ↓
     Documentation
          ↓
      IEEE Report
          ↓
     Presentation
```

---

# 11. Project Architecture

The final processor consists of the following major components:

```text
PC
 │
 ↓
Instruction Memory
 │
 ↓
Control Unit ───────────────┐
 │                          │
 ↓                          │
Register File               │
 │                          │
 ├────────→ ALU ← Immediate Generator
 │            │
 │            ↓
 │       Data Memory
 │            │
 └────────────┘
        │
        ↓
     Write Back
        │
        ↓
   Register File

Branch Logic
     │
     ↓
 Next PC MUX
     │
     ↓
     PC
```

---

# 12. Project Structure

```text
RISC-V-Processor/
│
├── README.md
│
├── src/
│   ├── ALU.v
│   ├── ControlUnit.v
│   ├── RegisterFile.v
│   ├── ImmGen.v
│   ├── PC.v
│   ├── BranchLogic.v
│   ├── InstructionMemory.v
│   ├── DataMemory.v
│   └── CPU.v
│
├── testbench/
│   ├── ALU_tb.v
│   ├── ControlUnit_tb.v
│   ├── RegisterFile_tb.v
│   ├── ImmGen_tb.v
│   └── CPU_tb.v
│
├── memory/
│   └── instructions.mem
│
└── docs/
    ├── datapath/
    ├── control-table/
    ├── waveforms/
    ├── IEEE_Report.pdf
    └── Presentation.pdf
```

---

# 13. Testing & Simulation

The final simulation must demonstrate:

- PC updates
- Instruction fetching
- Instruction execution
- Register writes
- ALU outputs
- Memory reads
- Memory writes
- Branching
- Correct overall CPU behavior

The team should use simple instructions during development before running the official test program.

Example instructions:

```text
addi x1, x0, 5
beq  x13, x14, Label
sd   x3, 0(x0)
slli x4, x9, 3
```

The instructions must be converted into machine code and loaded into the instruction memory.

---

# 14. Documentation

Documentation will be prepared **after the complete CPU has been integrated and tested**.

The documentation should include:

- Single-cycle datapath diagram
- Control truth table
- Module explanations
- Design methodology
- Simulation waveforms
- Final results
- Conclusion

Important screenshots and waveforms should be collected during development.

---

# 15. IEEE Report

**Responsible:** Habiba

The IEEE report will be prepared using the final project implementation and results.

The report should include:

- Introduction
- Datapath diagram
- Design methodology
- Control-unit truth table
- Explanation of modules
- Full simulation waveforms
- Results
- Conclusion

The final report must follow the IEEE format/template specified by the course.

---

# 16. Presentation

**Responsible:** Nour

The presentation will be prepared **after the IEEE report and final project results are completed**.

It should present:

- Project overview
- CPU architecture
- Datapath
- Individual modules
- Control Unit
- Instruction execution
- Integration
- Simulation results
- Final conclusions

All team members should understand the complete project and be able to explain their assigned part.

---

# 17. Final Deliverables

The final submission includes:

### Individual Work

Each member must provide:

- Their assigned Verilog module(s)
- A clear explanation of their work
- A testbench
- Simulation results

### Group Work

The team submits:

- Complete integrated CPU
- Instruction memory file
- Full simulation results
- IEEE-format report
- 10–15 minute presentation

---

# 18. Academic Integrity

All submitted work must be the team's own work.

Copying Verilog code or complete processor designs from another group or external sources is strictly prohibited.

Each team member must understand and be able to explain their implementation.

---

# 19. Team Members

- **Habiba** — Task 1 + IEEE Report
- **Ahmed Abosdeira** — Task 2
- **Tarek** — Task 3
- **Nour** — Task 4 + Presentation
- **All Members** — Task 5 + Final Integration + Testing + Documentation
