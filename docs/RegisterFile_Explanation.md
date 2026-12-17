# Register File --- Task 3

## 1. Overview

This document explains the **Register File** module implemented for the
Single-Cycle RISC-V Processor project. It also describes the testbench
and provides a section for documenting the simulation results.

The Register File stores the processor's general-purpose registers and
supplies operands to the datapath when instructions need to read
register values.

## 2. Design Specifications

The implementation supports the following requirements:

-   **32 registers:** `x0` through `x31`.
-   **64-bit width:** each register stores 64 bits.
-   **Two asynchronous read ports:** two registers can be read
    simultaneously.
-   **One synchronous write port:** data is written on the rising edge
    of the clock.
-   **Constant-zero register:** writes to `x0` are ignored, and reads
    from `x0` always return zero.

A 5-bit address is sufficient to select one of 32 registers because
(2\^5 = 32).

## 3. Module Interface

  ------------------------------------------------------------------------
  Signal           Direction                        Width Description
  ---------------- ---------------- --------------------- ----------------
  `clk`            Input                            1 bit Clock signal
                                                          used for
                                                          synchronous
                                                          writes.

  `RegWrite`       Input                            1 bit Enables the
                                                          write operation.

  `rs1`            Input                           5 bits Address of the
                                                          first register
                                                          to read.

  `rs2`            Input                           5 bits Address of the
                                                          second register
                                                          to read.

  `rd`             Input                           5 bits Address of the
                                                          destination
                                                          register to
                                                          write.

  `write_data`     Input                          64 bits Data to be
                                                          written into the
                                                          destination
                                                          register.

  `read_data1`     Output                         64 bits Data read using
                                                          `rs1`.

  `read_data2`     Output                         64 bits Data read using
                                                          `rs2`.
  ------------------------------------------------------------------------

## 4. Design Explanation

### 4.1 Register Storage

``` verilog
reg [63:0] registers [0:31];
```

This declaration creates an array of 32 registers, each 64 bits wide.
The array indices correspond to the architectural registers `x0` through
`x31`.

### 4.2 Asynchronous Read

``` verilog
assign read_data1 = (rs1 == 5'd0) ? 64'd0 : registers[rs1];
assign read_data2 = (rs2 == 5'd0) ? 64'd0 : registers[rs2];
```

These continuous assignments implement two independent read ports. When
a read address changes, its corresponding output reflects the selected
register's contents without waiting for a clock edge.

The conditional operator ensures that reading register `x0` always
returns zero.

### 4.3 Synchronous Write

``` verilog
always @(posedge clk) begin
    if (RegWrite && (rd != 5'd0))
        registers[rd] <= write_data;
end
```

A write occurs only on the rising edge of `clk`, and only when
`RegWrite` is asserted and `rd` is not zero. The nonblocking assignment
(`<=`) is used for sequential logic.

This prevents writes to `x0`, preserving its constant-zero behavior.

## 5. Testbench Explanation

The testbench instantiates the Register File module, generates a clock
with a 10 ns period, applies input values, and compares the outputs with
expected values.

The testbench uses:

-   `@(negedge clk)` to prepare inputs before the next rising edge.
-   `@(posedge clk)` to wait for the active write edge.
-   `#1` delays to allow signals to settle before checking outputs.
-   `===` to perform case equality, including comparisons involving
    unknown (`X`) values.

### Test Cases

  -----------------------------------------------------------------------------------
  Test Case               Purpose                 Expected Result
  ----------------------- ----------------------- -----------------------------------
  1\. Read `x0`           Verify that `x0` reads  `read_data1 = 0`
                          as zero.                

  2\. Write/read `x5`     Store `0x1234` in `x5`  `read_data1 = 0x1234`
                          and read it through     
                          port 1.                 

  3\. Write/read `x10`    Store a 64-bit value in `read_data2 = 0xDEADBEEF12345678`
                          `x10` and read it       
                          through port 2.         

  4\. Two read ports      Read `x5` and `x10`     Both outputs show their stored
                          simultaneously.         values.

  5\. Protect `x0`        Attempt to write all    Reading `x0` still returns zero.
                          ones to `x0`.           

  6\. Disable writing     Set `RegWrite = 0` and  The previous value in `x5` is
                          attempt to change `x5`. preserved.

  7\. Overwrite register  Write a new value       `x5` returns the new value.
                          (`0xABCD`) into `x5`.   

  8\. Asynchronous read   Change the read address The read output updates without
                          between clock edges.    waiting for a clock edge.

  9\. Boundary register   Write to and read from  The stored 64-bit value is returned
                          the last register,      correctly.
                          `x31`.                  
  -----------------------------------------------------------------------------------

## 6. Simulation Results

The design was simulated using **Icarus Verilog 12.0** on EDA
Playground.

### 6.1 Testbench Log

All nine test cases passed successfully.

**Insert the simulation log screenshot below:**

```{=html}
<!-- Replace the placeholder below with your simulation log image. -->
```
`[Insert Simulation Log Screenshot Here]`

### 6.2 Waveform

The waveform displays the clock, write control, register addresses,
write data, and read outputs over simulation time. It helps verify the
timing relationship between synchronous writes and asynchronous reads.

**Insert the waveform screenshot below:**

```{=html}
<!-- Replace the placeholder below with your waveform image. -->
```
`[Insert Waveform Screenshot Here]`

## 7. Conclusion

The Register File simulation completed successfully, with **9 out of 9
test cases passing**.

The results demonstrate the tested behavior of the 32 × 64-bit register
array, its two asynchronous read ports, its synchronous write port, the
`RegWrite` enable condition, and protection of register `x0`.

> Passing these test cases validates the behaviors covered by this
> testbench. It does not, by itself, prove that every possible input
> combination or the complete CPU integration has been verified.
