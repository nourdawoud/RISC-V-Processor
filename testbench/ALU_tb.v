// =====================================================================
// ALU_tb.v -- self-checking testbench for ALU.v (Task 1)
// =====================================================================
`timescale 1ns/1ps

module ALU_tb;

    reg  [63:0] A, B;
    reg  [3:0]  ALUControl;
    wire [63:0] Result;
    wire        BranchLogicZero;
    wire        Less;
    wire        LessUnsigned;

    integer pass_count = 0;
    integer fail_count = 0;

    ALU uut (
        .A(A),
        .B(B),
        .ALUControl(ALUControl),
        .Result(Result),
        .BranchLogicZero(BranchLogicZero),
        .Less(Less),
        .LessUnsigned(LessUnsigned)
    );

    // Dump all signals in ALU_tb and ALU to a VCD file for waveform viewing
    initial begin
        $dumpfile("ALU_tb.vcd");
        $dumpvars(0, ALU_tb);
    end

    task check;
        input [159:0] name;
        input [3:0]   op;
        input [63:0]  a_in, b_in;
        input [63:0]  exp_result;
        input         exp_zero;
        input         exp_less;
        input         exp_less_uns;
        begin
            ALUControl = op;
            A = a_in;
            B = b_in;
            #10;
            if (Result === exp_result &&
                BranchLogicZero === exp_zero &&
                Less === exp_less &&
                LessUnsigned === exp_less_uns) begin
                pass_count = pass_count + 1;
                $display("PASS  %0s | op=%b A=%h B=%h -> Res=%h BLZ=%b L=%b LU=%b",
                          name, op, a_in, b_in, Result, BranchLogicZero, Less, LessUnsigned);
            end else begin
                fail_count = fail_count + 1;
                $display("FAIL  %0s | op=%b A=%h B=%h -> Res=%h BLZ=%b L=%b LU=%b (exp Res=%h BLZ=%b L=%b LU=%b)",
                          name, op, a_in, b_in, Result, BranchLogicZero, Less, LessUnsigned,
                          exp_result, exp_zero, exp_less, exp_less_uns);
            end
        end
    endtask

    initial begin
        // ---------------- AND (0000) ----------------
        check("and basic",       4'b0000, 64'hF0F0F0F0F0F0F0F0, 64'hFFFF0000FFFF0000, 64'hF0F00000F0F00000, 1'b0, 1'b1, 1'b1);
        check("and zero",        4'b0000, 64'hAAAAAAAAAAAAAAAA, 64'h5555555555555555, 64'd0, 1'b1, 1'b1, 1'b0);

        // ---------------- OR (0001) ----------------
        check("or basic",        4'b0001, 64'hAAAAAAAAAAAAAAAA, 64'h5555555555555555, 64'hFFFFFFFFFFFFFFFF, 1'b0, 1'b1, 1'b0);
        check("or zero",         4'b0001, 64'd0, 64'd0, 64'd0, 1'b1, 1'b0, 1'b0);

        // ---------------- ADD (0010) ----------------
        check("add basic",       4'b0010, 64'd10, 64'd5, 64'd15, 1'b0, 1'b0, 1'b0);
        check("add zero",        4'b0010, 64'd0,  64'd0, 64'd0,  1'b1, 1'b0, 1'b0);
        check("add wrap",        4'b0010, 64'hFFFFFFFFFFFFFFFF, 64'd1, 64'd0, 1'b1, 1'b1, 1'b0);
        check("add negative",    4'b0010, 64'd5, -64'sd8, -64'sd3, 1'b0, 1'b0, 1'b1);

        // ---------------- XOR (0011) ----------------
        check("xor basic",       4'b0011, 64'hFF00FF00FF00FF00, 64'h0FF00FF00FF00FF0, 64'hF0F0F0F0F0F0F0F0, 1'b0, 1'b1, 1'b0);
        check("xor same",        4'b0011, 64'h1234567890ABCDEF, 64'h1234567890ABCDEF, 64'd0, 1'b1, 1'b0, 1'b0);

        // ---------------- SLL (0100) ----------------
        check("sll by 3",        4'b0100, 64'd1, 64'd3, 64'd8, 1'b0, 1'b1, 1'b1);
        check("sll by 0",        4'b0100, 64'h00000000DEADBEEF, 64'd0, 64'h00000000DEADBEEF, 1'b0, 1'b0, 1'b0);
        check("sll by 63",       4'b0100, 64'd1, 64'd63, 64'h8000000000000000, 1'b0, 1'b1, 1'b1);
        check("sll shift out",   4'b0100, 64'h8000000000000000, 64'd1, 64'd0, 1'b1, 1'b1, 1'b0);
        check("sll uses B[5:0]", 4'b0100, 64'd1, 64'd67, 64'd8, 1'b0, 1'b1, 1'b1);

        // ---------------- SRL (0101) ----------------
        check("srl by 3",        4'b0101, 64'd64, 64'd3, 64'd8, 1'b0, 1'b0, 1'b0);
        check("srl by 0",        4'b0101, 64'h00000000DEADBEEF, 64'd0, 64'h00000000DEADBEEF, 1'b0, 1'b0, 1'b0);
        check("srl by 63",       4'b0101, 64'h8000000000000000, 64'd63, 64'd1, 1'b0, 1'b1, 1'b0);
        check("srl logical",     4'b0101, 64'hFFFFFFFFFFFFFFFF, 64'd4, 64'h0FFFFFFFFFFFFFFF, 1'b0, 1'b1, 1'b0);

        // ---------------- SUB (0110) ----------------
        check("sub basic",       4'b0110, 64'd10, 64'd4, 64'd6, 1'b0, 1'b0, 1'b0);
        check("sub equal",       4'b0110, 64'd42, 64'd42, 64'd0, 1'b1, 1'b0, 1'b0);
        check("sub not equal",   4'b0110, 64'd42, 64'd41, 64'd1, 1'b0, 1'b0, 1'b0);
        check("sub negative",    4'b0110, 64'd3,  64'd5, -64'sd2, 1'b0, 1'b1, 1'b1);

        // ---------------- SLT (0111) signed ----------------
        check("slt true",        4'b0111, 64'd3, 64'd5, 64'd1, 1'b0, 1'b1, 1'b1);
        check("slt false",       4'b0111, 64'd5, 64'd3, 64'd0, 1'b1, 1'b0, 1'b0);
        check("slt equal",       4'b0111, 64'd7, 64'd7, 64'd0, 1'b1, 1'b0, 1'b0);
        check("slt -1 < 1",      4'b0111, -64'sd1, 64'd1, 64'd1, 1'b0, 1'b1, 1'b0);
        check("slt 1 < -1",      4'b0111, 64'd1, -64'sd1, 64'd0, 1'b1, 1'b0, 1'b1);
        check("slt -5 < -2",     4'b0111, -64'sd5, -64'sd2, 64'd1, 1'b0, 1'b1, 1'b1);

        // ---------------- SLTU (1000) unsigned ----------------
        check("sltu -1 < 1",     4'b1000, -64'sd1, 64'd1, 64'd0, 1'b1, 1'b1, 1'b0);
        check("sltu 1 < -1",     4'b1000, 64'd1, -64'sd1, 64'd1, 1'b0, 1'b0, 1'b1);
        check("sltu equal",      4'b1000, 64'd9, 64'd9, 64'd0, 1'b1, 1'b0, 1'b0);

        // ---------------- undefined control code ----------------
        check("invalid code 2",  4'b1111, 64'd1, 64'd2, 64'd0, 1'b1, 1'b1, 1'b1);

        #20;
        $display("-----------------------------------------");
        $display("ALU testbench finished: %0d passed, %0d failed", pass_count, fail_count);
        if (fail_count == 0) $display("ALL TESTS PASSED");
        else                 $display("SOME TESTS FAILED");
        $finish;
    end

endmodule