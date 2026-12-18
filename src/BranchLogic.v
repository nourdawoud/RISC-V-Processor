`timescale 1ns/1ps

module BranchLogic (
    input  wire [63:0] pc,
    input  wire [63:0] branch_immediate,
    input  wire        Branch,
    input  wire [2:0]  funct3,
    input  wire        Zero,
    input  wire        Less,
    input  wire        LessUnsigned,
    output reg         PCSrc,
    output wire [63:0] pc_plus4,
    output wire [63:0] branch_target,
    output wire [63:0] next_pc
);

    assign pc_plus4 = pc + 64'd4;
    assign branch_target = pc + branch_immediate;

    always @(*) begin
        PCSrc = 1'b0;

        if (Branch) begin
            case (funct3)
                3'b000: PCSrc = Zero;
                3'b001: PCSrc = ~Zero;
                3'b100: PCSrc = Less;
                3'b101: PCSrc = ~Less;
                3'b110: PCSrc = LessUnsigned;
                3'b111: PCSrc = ~LessUnsigned;
                default: PCSrc = 1'b0;
            endcase
        end
    end

    assign next_pc = PCSrc ? branch_target : pc_plus4;

endmodule
