# Immediate Generator 

## 1. Overview

This document explains the **Immediate Generator** module implemented for the Single-Cycle RISC-V Processor project. It also describes the testbench and provides sections for documenting the simulation results.

The Immediate Generator extracts immediate values from different fields of a 32-bit RISC-V instruction and extends them to 64 bits for use in the processor datapath.

It supports multiple instruction formats using a 2-bit control signal (`imm_type`).

## 2. Design Specifications

The implementation supports the following requirements:

- **32-bit instruction input:** Receives the complete RISC-V instruction.
- **64-bit immediate output:** Generates a 64-bit immediate value.
- **I-Type:** Supports immediate extraction for arithmetic, logical, and load instructions.
- **S-Type:** Supports immediate extraction for store instructions.
- **B-Type:** Reconstructs branch offsets from non-contiguous instruction fields.
- **Shift-Type:** Supports 6-bit shift amounts for RV64 instructions.
- **Sign Extension:** Extends signed I-Type, S-Type, and B-Type immediates to 64 bits.
- **Zero Extension:** Extends unsigned shift amounts to 64 bits.
- **Combinational Logic:** Updates the output directly according to the current inputs without requiring a clock signal.

### Immediate Type Encoding

| `imm_type` | Format | Supported Instructions |
|---|---|---|
| `00` | I-Type | ADDI, ANDI, ORI, XORI, LD |
| `01` | S-Type | SD |
| `10` | B-Type | BEQ and other branch instructions |
| `11` | Shift-Type | SLLI, SRLI |

## 3. Module Interface

| Signal | Direction | Width | Description |
|---|---|---|---|
| `instruction` | Input | 32 bits | Complete 32-bit RISC-V instruction |
| `imm_type` | Input | 2 bits | Selects the immediate format |
| `immediate` | Output | 64 bits | Generated 64-bit immediate value |

## 4. Design Explanation

### 4.1 Module Declaration

```verilog
module ImmediateGenerator (
    input  wire [31:0] instruction,
    input  wire [1:0]  imm_type,
    output reg  [63:0] immediate
);
```

The module receives a 32-bit instruction and a 2-bit immediate type selector. It generates a 64-bit immediate value.

### 4.2 I-Type Immediate

```verilog
2'b00: begin
    immediate = {{52{instruction[31]}}, instruction[31:20]};
end
```

- Extracts the 12-bit immediate from `instruction[31:20]`.
- Uses `instruction[31]` as the sign bit.
- Repeats the sign bit 52 times to extend the immediate to 64 bits.

Supported instructions include ADDI, ANDI, ORI, XORI, and LD.

### 4.3 S-Type Immediate

```verilog
2'b01: begin
    immediate = {
        {52{instruction[31]}},
        instruction[31:25],
        instruction[11:7]
    };
end
```

- Reconstructs the 12-bit immediate from two separate instruction fields.
- Uses `instruction[31]` for sign extension.
- Extends the result to 64 bits.

This format is used by the SD instruction.

### 4.4 B-Type Immediate

```verilog
2'b10: begin
    immediate = {
        {51{instruction[31]}},
        instruction[31],
        instruction[7],
        instruction[30:25],
        instruction[11:8],
        1'b0
    };
end
```

- Reconstructs the branch immediate from non-contiguous instruction fields.
- Uses `instruction[31]` as the sign bit.
- Appends a constant zero as the least significant bit.
- Extends the signed branch offset to 64 bits.

The least significant bit is already included in the generated immediate, so no additional left shift is required when calculating the branch target.

### 4.5 Shift-Type Immediate

```verilog
2'b11: begin
    immediate = {58'd0, instruction[25:20]};
end
```

- Extracts the 6-bit shift amount from `instruction[25:20]`.
- Supports RV64 shift amounts ranging from 0 to 63.
- Uses zero extension because the shift amount is an unsigned value.

### 4.6 Default Case

```verilog
default: begin
    immediate = 64'd0;
end
```

If `imm_type` does not match any supported format, the output is assigned zero.

### 4.7 Combinational Logic

```verilog
always @(*) begin
    case (imm_type)
        // Immediate format selection
    endcase
end
```

The `always @(*)` block describes combinational logic. The output updates whenever a relevant input changes, without requiring a clock edge.

## 5. Testbench Explanation

The testbench instantiates the Immediate Generator module, applies different instruction values and immediate types, and compares the actual output with the expected result.

The testbench uses:

- `reg [31:0] instruction` to provide instruction inputs.
- `reg [1:0] imm_type` to select the immediate format.
- `wire [63:0] immediate` to observe the generated output.
- `#10` delays to allow the combinational output to settle before checking.
- A reusable `check_result` task to compare actual and expected values.
- `===` for case equality, including comparisons involving unknown (`X`) and high-impedance (`Z`) values.
- `pass_count` and `fail_count` to track the test results.

### Test Cases

The testbench contains 19 test cases covering the following scenarios:

| Test Case | Purpose | Expected Result |
|---|---|---|
| 1. I-Type positive | Verify extraction of a positive immediate (10). | 10 |
| 2. I-Type negative | Verify negative immediate and sign extension. | -10 |
| 3. I-Type maximum | Verify maximum positive 12-bit value. | 2047 |
| 4. I-Type minimum | Verify minimum negative 12-bit value. | -2048 |
| 5. S-Type positive | Verify reconstruction of a positive S-Type immediate. | 16 |
| 6. S-Type negative | Verify negative S-Type immediate and sign extension. | -8 |
| 7. S-Type maximum | Verify maximum positive S-Type value. | 2047 |
| 8. S-Type minimum | Verify minimum negative S-Type value. | -2048 |
| 9. B-Type positive | Verify reconstruction of a positive branch offset. | 16 |
| 10. B-Type negative | Verify negative branch offset and sign extension. | -4 |
| 11. B-Type maximum | Verify maximum positive branch offset. | 4094 |
| 12. B-Type minimum | Verify minimum negative branch offset. | -4096 |
| 13. Shift amount | Verify extraction of a shift amount. | 3 |
| 14. Maximum shift | Verify maximum RV64 shift amount. | 63 |
| 15. Minimum shift | Verify minimum shift amount. | 0 |
| 16. Shift zero extension | Verify that the shift amount is zero-extended. | 32 |
| 17. Default case | Verify behavior with an unknown `imm_type`. | 0 |
| 18. Combinational update | Verify output changes when the instruction changes without a clock. | 25 |
| 19. Immediate type update | Verify output changes when `imm_type` changes. | 5 |

## 6. Simulation Results

The design was simulated using **Icarus Verilog** on EDA Playground.


## 6. Simulation Results

The design was simulated using **Icarus Verilog** on EDA Playground.

### 6.1 Testbench Log

All 19 test cases passed successfully.

<img width="116" alt="Immediate Generator Testbench Results" src="https://github.com/user-attachments/assets/d2f39cfc-0fe7-4d31-aa62-c9e82078e516" />

### 6.2 Waveform

The waveform displays the instruction input, immediate type selector, and generated immediate output over simulation time.

It helps verify the combinational behavior of the module and confirms that the output updates when the input instruction or immediate type changes.

<img width="959" alt="Immediate Generator Waveform" src="https://github.com/user-attachments/assets/0c07c79a-d58c-431d-aad9-a747dbba7b93" />


## 7. Conclusion

The Immediate Generator simulation completed successfully, with **19 out of 19 test cases passing**.

The results demonstrate the tested behavior of all four immediate formats: I-Type, S-Type, B-Type, and Shift-Type.

The verification also covers sign extension, zero extension, branch immediate reconstruction, default-case handling, and combinational output updates without requiring a clock.

> Passing these test cases validates the behaviors covered by this testbench. It does not, by itself, prove that every possible input combination or the complete CPU integration has been verified.
