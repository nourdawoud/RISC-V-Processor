`timescale 1ns/1ps
// =====================================================================
// ALU.v  --  Task 1: ALU & Arithmetic Logic Design
// CSC311 | Single-Cycle 64-bit RISC-V Processor
//
// Pure combinational 64-bit ALU. 4-bit ALUControl encoding aligned
// with team integration specification:
//
//   0000 AND   and, andi
//   0001 OR    or, ori
//   0010 ADD   add, addi, ld/sd address
//   0011 XOR   xor, xori
//   0100 SLL   sll, slli
//   0101 SRL   srl, srli
//   0110 SUB   sub, beq comparison
//   0111 SLT   signed less-than (blt)
//   1000 SLTU  unsigned less-than (bltu)
// =====================================================================
module ALU (
    input  wire [63:0] A,               // operand 1 (Read data 1)
    input  wire [63:0] B,               // operand 2 (Read data 2 or immediate)
    input  wire [3:0]  ALUControl,      // operation select from Control Unit
    output reg  [63:0] Result,          // ALU result
    output wire        BranchLogicZero, // 1 when Result == 0 (e.g., beq)
    output wire        Less,            // 1 when signed A < signed B (e.g., blt)
    output wire        LessUnsigned     // 1 when unsigned A < unsigned B (e.g., bltu)
);

    // ALU operation codes (team encoding)
    localparam ALU_AND  = 4'b0000;
    localparam ALU_OR   = 4'b0001;
    localparam ALU_ADD  = 4'b0010;
    localparam ALU_XOR  = 4'b0011;
    localparam ALU_SLL  = 4'b0100;
    localparam ALU_SRL  = 4'b0101;
    localparam ALU_SUB  = 4'b0110;
    localparam ALU_SLT  = 4'b0111;
    localparam ALU_SLTU = 4'b1000;

    // RV64: low 6 bits of second operand give shift amount
    wire [5:0] shamt = B[5:0];

    always @(*) begin
        case (ALUControl)
            ALU_AND : Result = A & B;
            ALU_OR  : Result = A | B;
            ALU_ADD : Result = A + B;
            ALU_XOR : Result = A ^ B;
            ALU_SLL : Result = A << shamt;
            ALU_SRL : Result = A >> shamt;
            ALU_SUB : Result = A - B;
            ALU_SLT : Result = ($signed(A) < $signed(B)) ? 64'd1 : 64'd0;
            ALU_SLTU: Result = (A < B) ? 64'd1 : 64'd0;
            default : Result = 64'd0;
        endcase
    end

    // Comparison outputs for branch / condition evaluation
    assign BranchLogicZero = (Result == 64'd0);
    assign Less            = ($signed(A) < $signed(B));
    assign LessUnsigned    = (A < B);

endmodule