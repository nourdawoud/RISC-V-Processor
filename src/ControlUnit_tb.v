
`timescale 1ns / 1ps

module ControlUnit_tb;

    reg [6:0] opcode;
    reg [2:0] funct3;
    reg [6:0] funct7;

    wire RegWrite;
    wire MemWrite;
    wire MemRead;
    wire ALUSrc;
    wire MemToReg;
    wire Branch;
    wire [3:0] ALUControl;

    integer passed;
    integer failed;

    ControlUnit uut (
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .RegWrite(RegWrite),
        .MemWrite(MemWrite),
        .MemRead(MemRead),
        .ALUSrc(ALUSrc),
        .MemToReg(MemToReg),
        .Branch(Branch),
        .ALUControl(ALUControl)
    );

    task check;
        input [6:0] op;
        input [2:0] f3;
        input [6:0] f7;
        input [9:0] expected;
        input [100*8:1] test_name;

        reg [9:0] actual;

        begin
            opcode = op;
            funct3 = f3;
            funct7 = f7;

            #10;

            actual = {
                RegWrite,
                MemWrite,
                MemRead,
                ALUSrc,
                MemToReg,
                Branch,
                ALUControl
            };

            if (actual === expected) begin
                $display("PASS: %0s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                $display("Expected: %b", expected);
                $display("Actual:   %b", actual);
                failed = failed + 1;
            end
        end
    endtask

    initial begin

        passed = 0;
        failed = 0;

        $display("------------------------------------");
        $display("   CONTROL UNIT TESTBENCH");
        $display("------------------------------------");

        // R-Type Instructions

        check(7'b0110011, 3'b000, 7'b0000000,
              10'b1000000000, "ADD");

        check(7'b0110011, 3'b000, 7'b0100000,
              10'b1000000001, "SUB");

        check(7'b0110011, 3'b111, 7'b0000000,
              10'b1000000010, "AND");

        check(7'b0110011, 3'b110, 7'b0000000,
              10'b1000000011, "OR");

        check(7'b0110011, 3'b100, 7'b0000000,
              10'b1000000100, "XOR");

        check(7'b0110011, 3'b001, 7'b0000000,
              10'b1000000101, "SLL");

        check(7'b0110011, 3'b101, 7'b0000000,
              10'b1000000110, "SRL");


        // I-Type Instructions

        check(7'b0010011, 3'b000, 7'b0000000,
              10'b1001000000, "ADDI");

        check(7'b0010011, 3'b111, 7'b0000000,
              10'b1001000010, "ANDI");

        check(7'b0010011, 3'b110, 7'b0000000,
              10'b1001000011, "ORI");

        check(7'b0010011, 3'b100, 7'b0000000,
              10'b1001000100, "XORI");

        check(7'b0010011, 3'b001, 7'b0000000,
              10'b1001000101, "SLLI");

        check(7'b0010011, 3'b101, 7'b0000000,
              10'b1001000110, "SRLI");


        // Memory Instructions

        check(7'b0000011, 3'b011, 7'b0000000,
              10'b1011100000, "LD");

        check(7'b0100011, 3'b011, 7'b0000000,
              10'b0101000000, "SD");


        // Branch Instructions

        check(7'b1100011, 3'b000, 7'b0000000,
              10'b0000010001, "BEQ");

        check(7'b1100011, 3'b100, 7'b0000000,
              10'b0000010111, "BLT");


        // Unsupported Instruction

        check(7'b1111111, 3'b000, 7'b0000000,
              10'b0000000000, "INVALID INSTRUCTION");


        // Invalid instruction formats

        check(7'b0000011, 3'b000, 7'b0000000,
              10'b0000000000, "INVALID LOAD");

        check(7'b0100011, 3'b000, 7'b0000000,
              10'b0000000000, "INVALID STORE");


        // Final Results

        $display("------------------------------------");
        $display("          TEST SUMMARY");
        $display("------------------------------------");

        $display("Passed Tests: %0d", passed);
        $display("Failed Tests: %0d", failed);
        $display("Total Tests:  %0d", passed + failed);

        if (failed == 0)
            $display("RESULT: ALL TESTS PASSED!");
        else
            $display("RESULT: SOME TESTS FAILED!");

        $display("------------------------------------");

        $finish;

    end

endmodule
