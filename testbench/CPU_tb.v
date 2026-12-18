`timescale 1ns/1ps

module CPU_tb;

    reg clk;
    reg reset;

    wire [63:0] pc_out;
    wire [31:0] instruction_out;
    wire [63:0] rs1_data_out;
    wire [63:0] rs2_data_out;
    wire [63:0] immediate_out;
    wire [63:0] alu_result_out;
    wire [63:0] memory_read_data_out;
    wire [63:0] writeback_data_out;
    wire [63:0] next_pc_out;
    wire [3:0]  alu_control_out;
    wire        reg_write_out;
    wire        mem_read_out;
    wire        mem_write_out;
    wire        branch_out;
    wire        pcsrc_out;

    integer pass_count;
    integer fail_count;
    integer cycle;

    CPU #(
        .IMEM_DEPTH(256),
        .PROGRAM_WORDS(9),
        .IMEM_FILE("instructions.mem")
    ) dut (
        .clk(clk),
        .reset(reset),
        .pc_out(pc_out),
        .instruction_out(instruction_out),
        .rs1_data_out(rs1_data_out),
        .rs2_data_out(rs2_data_out),
        .immediate_out(immediate_out),
        .alu_result_out(alu_result_out),
        .memory_read_data_out(memory_read_data_out),
        .writeback_data_out(writeback_data_out),
        .next_pc_out(next_pc_out),
        .alu_control_out(alu_control_out),
        .reg_write_out(reg_write_out),
        .mem_read_out(mem_read_out),
        .mem_write_out(mem_write_out),
        .branch_out(branch_out),
        .pcsrc_out(pcsrc_out)
    );

    // Clock: 10 ns period.
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task check_value;
        input [63:0] actual;
        input [63:0] expected;
        input [200*8:1] test_name;
        begin
            if (actual === expected) begin
                pass_count = pass_count + 1;
                $display("PASS: %0s | Value=%h", test_name, actual);
            end else begin
                fail_count = fail_count + 1;
                $display("FAIL: %0s | Expected=%h | Actual=%h",
                         test_name, expected, actual);
            end
        end
    endtask

    initial begin
        $dumpfile("CPU_tb.vcd");
        $dumpvars(0, CPU_tb);

        pass_count = 0;
        fail_count = 0;
        reset = 1'b1;

        // Mark x5 with a known value. The BEQ in the test program
        // must skip the instruction that would otherwise write 99 to x5.
        dut.register_file.registers[5] = 64'd55;

        // Keep reset active over two rising clock edges.
        repeat (2) @(posedge clk);
        @(negedge clk);
        reset = 1'b0;

        $display("==============================================");
        $display("       SINGLE-CYCLE CPU INTEGRATION TEST");
        $display("==============================================");

        // Eight instructions execute: the BEQ skips the instruction at PC=24.
        for (cycle = 0; cycle < 8; cycle = cycle + 1) begin
            @(posedge clk);
            #1;
            $display("Cycle %0d | PC=%h | Instruction=%h | Next PC=%h",
                     cycle + 1, pc_out, instruction_out, next_pc_out);
        end

        // Arithmetic and register write-back checks.
        check_value(dut.register_file.registers[1], 64'd5,
                    "ADDI writes 5 to x1");
        check_value(dut.register_file.registers[2], 64'd3,
                    "ADDI writes 3 to x2");
        check_value(dut.register_file.registers[3], 64'd8,
                    "ADD writes 8 to x3");

        // Store and load checks.
        check_value(dut.data_memory.memory[0], 64'd8,
                    "SD stores 8 at memory address 0");
        check_value(dut.register_file.registers[4], 64'd8,
                    "LD loads 8 into x4");

        // Branch check: x5 must retain its marker because PC=24 is skipped.
        check_value(dut.register_file.registers[5], 64'd55,
                    "BEQ skips the instruction that writes x5");

        // Instructions after the taken branch must execute.
        check_value(dut.register_file.registers[6], 64'd12,
                    "Instruction after branch writes 12 to x6");
        check_value(dut.register_file.registers[7], 64'd7,
                    "Next instruction writes 7 to x7");

        // After the eight executed instructions, PC advances to address 36.
        check_value(pc_out, 64'd36,
                    "PC follows the taken branch and advances to 36");

        $display("----------------------------------------------");
        $display("CPU TEST SUMMARY");
        $display("Passed: %0d", pass_count);
        $display("Failed: %0d", fail_count);
        $display("----------------------------------------------");

        $finish;
    end

endmodule
