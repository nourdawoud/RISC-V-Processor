`timescale 1ns / 1ps

module ControlUnit_tb;

    reg  [6:0] opcode;
    reg  [2:0] funct3;
    reg  [6:0] funct7;

    wire RegWrite;
    wire MemWrite;
    wire MemRead;
    wire ALUSrc;
    wire MemToReg;
    wire Branch;
    wire [3:0] ALUControl;
    wire [1:0] imm_type;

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
        .ALUControl(ALUControl),
        .imm_type(imm_type)
    );

    // Expected/actual layout:
    // {RegWrite, MemWrite, MemRead, ALUSrc, MemToReg, Branch,
    //  ALUControl[3:0], imm_type[1:0]}
    task check;
        input [6:0] op;
        input [2:0] f3;
        input [6:0] f7;
        input [11:0] expected;
        input [160*8:1] test_name;
        reg [11:0] actual;
        begin
            opcode = op;
            funct3 = f3;
            funct7 = f7;
            #10;
            actual = {
                RegWrite, MemWrite, MemRead, ALUSrc, MemToReg, Branch,
                ALUControl, imm_type
            };
            if (actual === expected) begin
                $display("PASS: %0s", test_name);
                passed = passed + 1;
            end else begin
                $display("FAIL: %0s", test_name);
                $display("  Expected: %012b", expected);
                $display("  Actual:   %012b", actual);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        passed = 0;
        failed = 0;

        $display("==============================================");
        $display("       CONTROL UNIT SELF-CHECKING TEST");
        $display("==============================================");

        // R-type: {controls=000000, ALU, imm=00}
        check(7'b0110011, 3'b000, 7'b0000000, 12'b100000001000, "R-type ADD");
        check(7'b0110011, 3'b000, 7'b0100000, 12'b100000011000, "R-type SUB");
        check(7'b0110011, 3'b111, 7'b0000000, 12'b100000000000, "R-type AND");
        check(7'b0110011, 3'b110, 7'b0000000, 12'b100000000100, "R-type OR");
        check(7'b0110011, 3'b100, 7'b0000000, 12'b100000001100, "R-type XOR");
        check(7'b0110011, 3'b001, 7'b0000000, 12'b100000010000, "R-type SLL");
        check(7'b0110011, 3'b101, 7'b0000000, 12'b100000010100, "R-type SRL");

        // I-type arithmetic/logical: immediate format 00
        check(7'b0010011, 3'b000, 7'b0000000, 12'b100100001000, "ADDI");
        check(7'b0010011, 3'b111, 7'b0000000, 12'b100100000000, "ANDI");
        check(7'b0010011, 3'b110, 7'b0000000, 12'b100100000100, "ORI");
        check(7'b0010011, 3'b100, 7'b0000000, 12'b100100001100, "XORI");

        // RV64 shift-immediate: imm_type 11, including shamt[5] = 1
        check(7'b0010011, 3'b001, 7'b0000000, 12'b100100010011, "SLLI shamt[5]=0");
        check(7'b0010011, 3'b001, 7'b0000001, 12'b100100010011, "SLLI shamt[5]=1");
        check(7'b0010011, 3'b101, 7'b0000000, 12'b100100010111, "SRLI shamt[5]=0");
        check(7'b0010011, 3'b101, 7'b0000001, 12'b100100010111, "SRLI shamt[5]=1");

        // Memory instructions
        check(7'b0000011, 3'b011, 7'b0000000, 12'b101110001000, "LD I-type immediate");
        check(7'b0100011, 3'b011, 7'b0000000, 12'b010100001001, "SD S-type immediate");

        // All six supported branch conditions; funct3 remains the selector
        // consumed by the external Branch Logic.
        check(7'b1100011, 3'b000, 7'b0000000, 12'b000001011010, "BEQ");
        check(7'b1100011, 3'b001, 7'b0000000, 12'b000001011010, "BNE");
        check(7'b1100011, 3'b100, 7'b0000000, 12'b000001011110, "BLT");
        check(7'b1100011, 3'b101, 7'b0000000, 12'b000001011110, "BGE");
        check(7'b1100011, 3'b110, 7'b0000000, 12'b000001100010, "BLTU");
        check(7'b1100011, 3'b111, 7'b0000000, 12'b000001100010, "BGEU");

        // Unsupported encodings must have no side effects.
        check(7'b1111111, 3'b000, 7'b0000000, 12'b000000001000, "Invalid opcode");
        check(7'b0000011, 3'b000, 7'b0000000, 12'b000000001000, "Invalid LOAD funct3");
        check(7'b0100011, 3'b000, 7'b0000000, 12'b000000001000, "Invalid STORE funct3");
        check(7'b1100011, 3'b010, 7'b0000000, 12'b000000001000, "Invalid BRANCH funct3");
        check(7'b0110011, 3'b000, 7'b0000001, 12'b000000001000, "Invalid R-type funct7");
        check(7'b0110011, 3'b010, 7'b0000000, 12'b000000001000, "Invalid R-type funct3");
        check(7'b0010011, 3'b001, 7'b0000010, 12'b000000001000, "Invalid SLLI encoding");
        check(7'b0010011, 3'b010, 7'b0000000, 12'b000000001000, "Invalid I-type funct3");

        $display("----------------------------------------------");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("Total : %0d", passed + failed);
        if (failed == 0)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: TESTS FAILED");
        $display("==============================================");
        $finish;
    end

endmodule
