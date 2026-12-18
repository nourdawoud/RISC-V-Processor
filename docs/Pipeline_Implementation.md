# Five-Stage Pipelined CPU Extension

This pipeline implementation is a separate extension to the required single-cycle processor. It does not replace `src/CPU.v`.

## Pipeline stages

| Stage | Main work |
|---|---|
| IF | Fetch the instruction using the byte-addressed PC |
| ID | Decode controls, read registers, generate immediates |
| EX | Forward operands, execute the ALU, resolve branches |
| MEM | Read or write 64-bit data memory |
| WB | Write ALU or load data back to the register file |

## Source modules

All pipeline-specific modules are under `src/pipeline/`:

- `IF_ID_Register.v` — stores the fetched PC and instruction; supports enable/stall and flush.
- `ID_EX_Register.v` — carries operand values, immediate, register indexes, and control signals into EX; flush clears side-effect controls.
- `EX_MEM_Register.v` — carries the ALU result, forwarded store data, destination register, and memory/write-back controls.
- `MEM_WB_Register.v` — carries ALU/load results and write-back controls to WB.
- `HazardDetectionUnit.v` — detects a load-use dependency and requests a one-cycle stall.
- `ForwardingUnit.v` — selects operands from EX/MEM or MEM/WB when available.
- `PipelinedCPU.v` — connects the five stages and existing single-cycle functional modules.

The pipeline reuses the existing `ALU.v`, `ControlUnit.v`, `RegisterFile.v`, `ImmediateGenerator.v`, `InstructionMemory.v`, `DataMemory.v`, and `BranchLogic.v`.

## Hazard behavior

- **Forwarding:** EX/MEM ALU results have priority; MEM/WB write-back data is the fallback. A load in EX/MEM is not forwarded as if its ALU address were the loaded data.
- **Load-use:** when an instruction in ID depends on a load currently in EX, the PC and IF/ID register hold while ID/EX receives a bubble.
- **Branch:** branches are resolved in EX. A taken branch redirects the PC and flushes the younger IF/ID and ID/EX instructions.
- **ID write-through:** if WB writes a register while ID reads the same register, the WB value is bypassed into the ID/EX input.

## Testbenches

Pipeline testbenches are under `testbench/pipeline/`:

- `IF_ID_Register_tb.v`
- `ID_EX_Register_tb.v`
- `EX_MEM_Register_tb.v`
- `MEM_WB_Register_tb.v`
- `HazardDetectionUnit_tb.v`
- `ForwardingUnit_tb.v`
- `PipelinedCPU_tb.v`

The integration testbench uses the root-level `instructions.mem` program and checks register results, the stored/loaded doubleword, the wrong-path instruction flush, load-use stall detection, branch detection, and forwarding activity.

## EDA Playground source includes

For the pipelined CPU integration run, place these includes in `design.sv` (one per line):

```verilog
`include "InstructionMemory.v"
`include "ControlUnit.v"
`include "RegisterFile.v"
`include "ImmediateGenerator.v"
`include "ALU.v"
`include "BranchLogic.v"
`include "DataMemory.v"
`include "IF_ID_Register.v"
`include "ID_EX_Register.v"
`include "EX_MEM_Register.v"
`include "MEM_WB_Register.v"
`include "HazardDetectionUnit.v"
`include "ForwardingUnit.v"
`include "PipelinedCPU.v"
```

Use `testbench/pipeline/PipelinedCPU_tb.v` as the testbench and keep `instructions.mem` as a separate text file in the simulation directory.

The implementation should be considered verified only after the testbenches have been run in the simulator and their actual logs reviewed.
