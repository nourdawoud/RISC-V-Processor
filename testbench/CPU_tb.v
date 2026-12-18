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
    reg [63:0] expected_pc;

    CPU #(
        .IMEM_DEPTH(256),
        .PROGRAM_WORDS(22),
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

    // Clock: 10 ns period
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Check task
    task check_value;
        input [63:0] actual;
        input [63:0] expected;
        input [200*8:1] test_name;

        begin
            if (actual === expected) begin
                pass_count = pass_count + 1;
                $display("PASS: %0s | Value=%h",
                         test_name, actual);
            end
            else begin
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

        // Reset for two clock cycles
        repeat (2) @(posedge clk);

        @(negedge clk);
        reset = 1'b0;

        // Seed the destinations of wrong-path instructions with known
        // markers. If either branch fails to skip its instruction,
        // that register will be overwritten with 99.
        dut.register_file.registers[17] = 64'd55;
        dut.register_file.registers[19] = 64'd77;

        $display("================================================");
        $display("       SINGLE-CYCLE RISC-V CPU TESTBENCH");
        $display("       22-WORD PROGRAM: BRANCH + PC TRACE");
        $display("================================================");

        // Execute the 20 instruction steps in the updated 22-word program.
        // Check the branch decision BEFORE the active edge updates the PC.
        for (cycle = 0; cycle < 20; cycle = cycle + 1) begin

            // BEQ at PC=64 must branch to PC=72.
            if (pc_out === 64'd64) begin
                check_value(instruction_out, 64'h00108463,
                            "BEQ instruction is fetched at PC=64");
                check_value({63'd0, branch_out}, 64'd1,
                            "BEQ asserts Branch");
                check_value({63'd0, pcsrc_out}, 64'd1,
                            "BEQ condition is taken");
                check_value(immediate_out, 64'd8,
                            "BEQ immediate is +8");
                check_value(next_pc_out, 64'd72,
                            "BEQ selects branch target PC=72");
            end

            // BLT at PC=72 must branch to PC=80 because x2=3 and x1=5.
            if (pc_out === 64'd72) begin
                check_value(instruction_out, 64'h00114463,
                            "BLT instruction is fetched at PC=72");
                check_value({63'd0, branch_out}, 64'd1,
                            "BLT asserts Branch");
                check_value({63'd0, dut.Less}, 64'd1,
                            "BLT signed comparison is true");
                check_value({63'd0, pcsrc_out}, 64'd1,
                            "BLT condition is taken");
                check_value(immediate_out, 64'd8,
                            "BLT immediate is +8");
                check_value(next_pc_out, 64'd80,
                            "BLT selects branch target PC=80");
            end

            @(posedge clk);
            #1;

            // Verify the actual sequential PC update after every instruction.
            if (cycle < 16)
                expected_pc = (cycle + 1) * 4;
            else begin
                case (cycle)
                    16: expected_pc = 64'd72; // BEQ skips PC=68.
                    17: expected_pc = 64'd80; // BLT skips PC=76.
                    18: expected_pc = 64'd84; // ADDI at PC=80.
                    19: expected_pc = 64'd88; // NOP at PC=84.
                    default: expected_pc = 64'hxxxxxxxxxxxxxxxx;
                endcase
            end

            check_value(pc_out, expected_pc,
                        "PC trace after instruction step");

            $display(
                "Cycle %0d | PC=%h | Instruction=%h | Next PC=%h",
                cycle + 1,
                pc_out,
                instruction_out,
                next_pc_out
            );
        end

        $display("");
        $display("=============== TEST CASES ===============");

        // 1-15: Arithmetic and Register Operations

        check_value(dut.register_file.registers[1], 64'd5,
                    "TC01: ADDI x1 = 5");

        check_value(dut.register_file.registers[2], 64'd3,
                    "TC02: ADDI x2 = 3");

        check_value(dut.register_file.registers[3], 64'd8,
                    "TC03: ADD x3 = 5 + 3");

        check_value(dut.register_file.registers[4], 64'd2,
                    "TC04: SUB x4 = 5 - 3");

        check_value(dut.register_file.registers[5], 64'd1,
                    "TC05: AND x5 = 5 & 3");

        check_value(dut.register_file.registers[6], 64'd7,
                    "TC06: OR x6 = 5 | 3");

        check_value(dut.register_file.registers[7], 64'd6,
                    "TC07: XOR x7 = 5 ^ 3");

        check_value(dut.register_file.registers[8], 64'd40,
                    "TC08: SLL x8 = 5 << 3");

        check_value(dut.register_file.registers[9], 64'd0,
                    "TC09: SRL x9 = 5 >> 3");

        check_value(dut.register_file.registers[10], 64'd1,
                    "TC10: ANDI x10 = 5 & 3");

        check_value(dut.register_file.registers[11], 64'd11,
                    "TC11: ORI x11 = 3 | 8");

        check_value(dut.register_file.registers[12], 64'd6,
                    "TC12: XORI x12 = 5 ^ 3");

        check_value(dut.register_file.registers[13], 64'd20,
                    "TC13: SLLI x13 = 5 << 2");

        check_value(dut.register_file.registers[14], 64'd2,
                    "TC14: SRLI x14 = 5 >> 1");

        check_value(dut.register_file.registers[15], 64'd8,
                    "TC15: LD loads 8 into x15");

        // 16: Data Memory

        check_value(dut.data_memory.memory[0], 64'd8,
                    "TC16: SD stores 8 at memory address 0");

        // 17-18: Branch Verification

        check_value(dut.register_file.registers[17], 64'd55,
                    "TC17: BEQ skips instruction writing 99 to x17");

        check_value(dut.register_file.registers[19], 64'd77,
                    "TC18: BLT skips instruction writing 99 to x19");

        // 19: Instruction after branches

        check_value(dut.register_file.registers[18], 64'd12,
                    "TC19: Final ADDI writes 12 to x18");

        // 20: Program Counter

        check_value(pc_out, 64'd88,
                    "TC20: PC reaches address 88 correctly");

        // Summary

        $display("");
        $display("================================================");
        $display("                 TEST SUMMARY");
        $display("================================================");

        $display("Total Tests : %0d", pass_count + fail_count);
        $display("Passed      : %0d", pass_count);
        $display("Failed      : %0d", fail_count);

        if (fail_count == 0)
            $display("RESULT: ALL TESTS PASSED!");
        else
            $display("RESULT: SOME TESTS FAILED!");

        $display("================================================");

        $finish;
    end

endmodule
