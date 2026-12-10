`timescale 1ns/1ps

module BranchLogic (
    input  wire [63:0] pc,
    input  wire [63:0] branch_immediate,
    input  wire        Branch,
    input  wire [2:0]  funct3,
    input  wire        Zero,
    input  wire        Less,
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
                3'b100: PCSrc = Less;
                default: PCSrc = 1'b0;
            endcase
        end
    end

    assign next_pc = PCSrc ? branch_target : pc_plus4;

endmodule
