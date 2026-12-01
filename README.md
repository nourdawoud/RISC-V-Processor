# Single-Cycle RISC-V Processor

## Project Overview

This project focuses on designing, implementing, and simulating a complete **Single-Cycle RISC-V Processor** using **Verilog HDL**.

The processor follows the single-cycle datapath introduced in **CSC311 – Introduction to Computer Architecture**. The design implements the required processor components and integrates them into a complete datapath capable of fetching, decoding, executing, and verifying RISC-V instructions.

The processor will be developed and tested using **Vivado Design Suite simulation only**. No FPGA hardware deployment is required.

> **Note:** The ALU Control Unit and Main Control Unit are implemented as a single merged **Control Unit**, as required by the project specification.

---

## Objectives

The main objectives of this project are to:

- Understand the internal structure and operation of a CPU.
- Design the building blocks of a RISC-V processor using Verilog.
- Implement a complete single-cycle datapath.
- Implement the required RISC-V instruction set.
- Integrate all processor modules correctly.
- Load and execute machine-code instructions.
- Simulate and debug the processor using Vivado.
- Analyze simulation waveforms to verify correct processor behavior.
- Produce an IEEE-format technical report.
- Present the complete processor design and simulation results.

---

## Processor Architecture

The processor is based on a **Single-Cycle RISC-V Datapath**.

Each instruction is completed within one clock cycle through the following general stages:

```text
        ┌─────────────┐
        │     PC      │
        └──────┬──────┘
               │
               ▼
     ┌───────────────────┐
     │ Instruction Memory│
     └─────────┬─────────┘
               │
               ▼
     ┌───────────────────┐
     │   Control Unit    │
     └───────────────────┘
               │
        ┌──────┴──────┐
        │             │
        ▼             ▼
┌──────────────┐  ┌──────────────┐
│ Register File│  │   ImmGen     │
└──────┬───────┘  └──────┬───────┘
       │                 │
       └────────┬────────┘
                ▼
          ┌───────────┐
          │    ALU    │
          └─────┬─────┘
                │
        ┌───────┴────────┐
        │                │
        ▼                ▼
┌──────────────┐   ┌──────────────┐
│ Data Memory  │   │ Branch Logic │
└──────┬───────┘   └──────┬───────┘
       │                  │
       └────────┬─────────┘
                ▼
          ┌───────────┐
          │ Write Back│
          └───────────┘
```

---

## Main Components

The processor consists of the following major modules:

### 1. Program Counter (PC)

The Program Counter stores the address of the current instruction.

For normal sequential execution:

```text
Next PC = PC + 4
```

For branch instructions, the next PC may instead be the calculated branch target.

---

### 2. Instruction Memory

Instruction Memory stores the machine-code instructions executed by the processor.

Requirements:

- Preloaded with machine code.
- Word-aligned addressing.
- Provides the instruction corresponding to the current PC.
- Contains the test program used to verify the processor.

---

### 3. Control Unit

The Control Unit decodes the instruction and generates the required control signals.

The project requires the **Main Control Unit and ALU Control Unit to be merged into one module**.

The Control Unit generates:

- `RegWrite`
- `MemWrite`
- `MemRead`
- `ALUSrc`
- `MemToReg`
- `Branch`
- `ALUControl`

The ALU operation is determined directly from the instruction fields such as:

- Opcode
- `funct3`
- `funct7`

---

### 4. Register File

The Register File contains:

- 32 registers
- 64-bit registers
- Two read ports
- One write port

Important requirements:

- Register `x0` must always contain zero.
- Register writes occur synchronously.
- Register reads are asynchronous.

This allows two source registers to be read simultaneously and the result to be written to a destination register when required.

---

### 5. Immediate Generator

The Immediate Generator extracts and sign-extends immediate values from different RISC-V instruction formats.

It must support immediates for:

- `addi`
- `andi`
- `ori`
- `xori`
- `ld`
- `sd`
- `beq`
- Shift-immediate instructions

The generated immediate is then used by the ALU or branch logic depending on the instruction.

---

### 6. ALU

The Arithmetic Logic Unit performs arithmetic, logical, and shift operations.

The required operations include:

| Operation | Description         |
| --------- | ------------------- |
| `ADD`     | Addition            |
| `SUB`     | Subtraction         |
| `AND`     | Bitwise AND         |
| `OR`      | Bitwise OR          |
| `XOR`     | Bitwise XOR         |
| `SLL`     | Logical Shift Left  |
| `SRL`     | Logical Shift Right |

The ALU is also used to calculate memory addresses and perform operations required by branch instructions.

---

### 7. Data Memory

Data Memory is used by load and store instructions.

The processor must support:

- `ld` — Load Doubleword
- `sd` — Store Doubleword

For a load instruction, data is read from memory and returned to the Register File.

For a store instruction, data from the Register File is written to memory.

---

### 8. Branch Logic

The Branch Logic determines whether a branch instruction should change the normal program flow.

The processor must support branching instructions including:

- `beq`
- `blt`
- and other required branch instructions specified by the project.

The branch logic calculates the branch target and determines whether the PC should continue with:

```text
PC + 4
```

or jump to the branch target.

---

## Supported Instruction Set

The processor must support the required instruction categories specified in the project.

### R-Type Instructions

Arithmetic and logical operations:

```text
add
sub
and
or
xor
sll
srl
```

### I-Type Arithmetic Instructions

```text
addi
andi
ori
xori
```

### Shift-Immediate Instructions

```text
slli
srli
```

### Memory Instructions

```text
ld
sd
```

### Branch Instructions

```text
beq
blt
...
```

The final implementation must support the required instructions defined in the project specification.

---

## Control Signals

The main control signals used throughout the datapath are:

| Signal       | Purpose                                          |
| ------------ | ------------------------------------------------ |
| `RegWrite`   | Enables writing a result to the Register File    |
| `MemWrite`   | Enables writing data to Data Memory              |
| `MemRead`    | Enables reading data from Data Memory            |
| `ALUSrc`     | Selects the second ALU input                     |
| `MemToReg`   | Selects memory data or ALU result for write-back |
| `Branch`     | Indicates a branch instruction                   |
| `ALUControl` | Determines the ALU operation                     |

---

## Instruction Execution Flow

A typical instruction passes through the following process:

### 1. Instruction Fetch

The PC provides the address of the instruction.

```text
PC → Instruction Memory → Instruction
```

### 2. Instruction Decode

The instruction fields are decoded by the Control Unit.

The Register File and Immediate Generator provide the required operands.

### 3. Execute

The ALU performs the required operation.

For example:

```text
add x3, x1, x2
```

The ALU calculates:

```text
x1 + x2
```

### 4. Memory Access

For memory instructions:

```text
ld → read from Data Memory
sd → write to Data Memory
```

### 5. Write Back

The result is written back to the destination register when `RegWrite` is enabled.

### 6. PC Update

The PC is updated to:

```text
PC + 4
```

or to a branch target when a branch is taken.

---

## Example Instructions

The project specification provides example instructions that can be used for preliminary testing:

```assembly
addi x1, x0, 5
beq  x13, x14, Label
sd   x3, 0(x0)
slli x4, x9, 3
```

These instructions must be converted into machine code before being loaded into Instruction Memory.

The official test program will be used later to verify the complete processor.

---

## Simulation and Verification

The processor will be verified using **Vivado's built-in simulator**.

Simulation should verify:

- Correct PC updates
- Correct instruction fetching
- Correct instruction decoding
- Correct control signals
- Correct register reads
- Correct register writes
- Correct ALU results
- Correct memory reads
- Correct memory writes
- Correct branch behavior
- Correct execution of the complete test program

Important signals should be added to the waveform viewer to make processor execution easy to analyze.

---

## Testing Strategy

Testing will be performed progressively.

### Component-Level Testing

Each major component should first be tested independently.

Examples:

```text
ALU
Register File
Immediate Generator
Control Unit
PC / Branch Logic
```

Each component should have an appropriate testbench.

### Integration Testing

After individual components are verified, they are connected together to form the complete processor.

The integrated CPU should then be tested using machine-code instructions.

### Full Processor Testing

The final simulation should execute a complete RISC-V test program and demonstrate:

```text
Instruction Fetch
        ↓
Instruction Decode
        ↓
Execution
        ↓
Memory Access
        ↓
Write Back
        ↓
PC Update
```

---

## Project Structure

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
├── docs/
│   ├── datapath/
│   ├── control-table/
│   └── waveforms/
│
├── report/
│   └── IEEE_Report.pdf
│
└── presentation/
    └── Presentation.pdf
```

---

## Tools

The project uses:

- **Verilog HDL**
- **Vivado Design Suite**
- **Vivado Simulator**
- A RISC-V assembler or online assembler for generating machine code

> The project is simulation-based and does not require FPGA hardware deployment.

---

## Project Deliverables

### Individual Work

Each individual component should include:

- Verilog implementation
- Explanation of the module
- Testbench
- Simulation results

### Group Work

The complete project should include:

1. Complete CPU with all modules integrated.
2. Instruction Memory file containing the test machine code.
3. Full simulation results showing:
   - PC updates
   - Instruction execution
   - Register writes
   - ALU outputs
   - Memory reads/writes
   - Branching
4. Professional IEEE-format report.
5. 10–15 minute presentation.

---

## IEEE Report

The final report should contain:

1. Introduction
2. Datapath Diagram
3. Design Methodology
4. Control Unit Truth Table
5. Explanation of Modules
6. Full Simulation Waveforms
7. Results and Discussion
8. Conclusion

The single-cycle RISC-V datapath should be included in the report and used as a guide for the implementation.

---

## Verification Checklist

Before considering the processor complete, verify the following:

- [ ] PC updates correctly.
- [ ] Instruction Memory returns the correct instruction.
- [ ] Control Unit generates correct control signals.
- [ ] Register File correctly reads registers.
- [ ] Register File correctly writes registers.
- [ ] `x0` always remains zero.
- [ ] Immediate Generator produces correct immediates.
- [ ] ALU performs all required operations.
- [ ] Data Memory supports `ld`.
- [ ] Data Memory supports `sd`.
- [ ] Branch instructions update the PC correctly.
- [ ] All modules are correctly connected.
- [ ] Full CPU simulation runs successfully.
- [ ] Waveforms clearly demonstrate correct execution.
- [ ] Test machine code is correctly loaded into Instruction Memory.

---

## Academic Integrity

All submitted work must be original.

The project specification states that copying Verilog code or design files from another group or external sources is strictly prohibited and may result in disciplinary action.

---

## Course Information

**Course:** CSC311 – Introduction to Computer Architecture
**Project:** Single-Cycle RISC-V Processor Design
**Institution:** Nile University
**School:** ITCS
**Semester:** SPR'26

---

## Project Status

This repository contains the implementation, verification, documentation, and final presentation materials for the Single-Cycle RISC-V Processor project.
