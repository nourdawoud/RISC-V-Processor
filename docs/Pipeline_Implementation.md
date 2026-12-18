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

The pipeline integration test uses the separate root-level `pipeline_instructions.mem` program so it can exercise pipeline-specific behavior without changing the single-cycle CPU program in `instructions.mem`.

The 10-word pipeline program performs these checks:

| Address | Instruction | Purpose |
|---|---|---|
| 0x00 | `addi x1, x0, 5` | Initialize x1 |
| 0x04 | `addi x2, x0, 3` | Initialize x2 |
| 0x08 | `add x3, x1, x2` | Exercise forwarding |
| 0x0C | `sd x3, 0(x0)` | Store the result |
| 0x10 | `ld x4, 0(x0)` | Load the stored value |
| 0x14 | `addi x8, x4, 1` | Immediate load-use dependency; expect one stall |
| 0x18 | `beq x1, x1, +8` | Taken branch |
| 0x1C | `addi x5, x0, 99` | Wrong-path instruction; must be flushed |
| 0x20 | `addi x6, x0, 12` | First instruction after the branch |
| 0x24 | `addi x7, x2, 4` | Following instruction |

The integration testbench checks the register and memory results, the wrong-path instruction flush, load-use stall detection, branch detection, forwarding activity, and that x0 remains zero. The expected final integration summary is 13 passed checks and zero failures when run with the matching RTL sources and memory file.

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

Use `testbench/pipeline/PipelinedCPU_tb.v` as the testbench and keep `pipeline_instructions.mem` as a separate text file in the simulation directory. The single-cycle CPU continues to use the root-level `instructions.mem` file.

The implementation should be considered verified only after the testbenches have been run in the simulator and their actual logs reviewed.
