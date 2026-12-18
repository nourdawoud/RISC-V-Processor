`timescale 1ns/1ps

module ID_EX_Register (
    input  wire        clk,
    input  wire        reset,
    input  wire        flush,

    input  wire [63:0] pc_in,
    input  wire [63:0] rs1_value_in,
    input  wire [63:0] rs2_value_in,
    input  wire [63:0] immediate_in,

    input  wire [4:0]  rs1_in,
    input  wire [4:0]  rs2_in,
    input  wire [4:0]  rd_in,
    input  wire [2:0]  funct3_in,
    input  wire [3:0]  ALUControl_in,

    input  wire        RegWrite_in,
    input  wire        MemRead_in,
    input  wire        MemWrite_in,
    input  wire        MemToReg_in,
    input  wire        ALUSrc_in,
    input  wire        Branch_in,

    output reg [63:0]  pc_out,
    output reg [63:0]  rs1_value_out,
    output reg [63:0]  rs2_value_out,
    output reg [63:0]  immediate_out,

    output reg [4:0]   rs1_out,
    output reg [4:0]   rs2_out,
    output reg [4:0]   rd_out,
    output reg [2:0]   funct3_out,
    output reg [3:0]   ALUControl_out,

    output reg         RegWrite_out,
    output reg         MemRead_out,
    output reg         MemWrite_out,
    output reg         MemToReg_out,
    output reg         ALUSrc_out,
    output reg         Branch_out
);

    always @(posedge clk) begin
        if (reset || flush) begin
            pc_out          <= 64'd0;
            rs1_value_out   <= 64'd0;
            rs2_value_out   <= 64'd0;
            immediate_out   <= 64'd0;
            rs1_out         <= 5'd0;
            rs2_out         <= 5'd0;
            rd_out          <= 5'd0;
            funct3_out      <= 3'd0;
            ALUControl_out  <= 4'd0;

            // Clearing all side-effect controls inserts a safe bubble.
            RegWrite_out    <= 1'b0;
            MemRead_out     <= 1'b0;
            MemWrite_out    <= 1'b0;
            MemToReg_out    <= 1'b0;
            ALUSrc_out      <= 1'b0;
            Branch_out      <= 1'b0;
        end else begin
            pc_out          <= pc_in;
            rs1_value_out   <= rs1_value_in;
            rs2_value_out   <= rs2_value_in;
            immediate_out   <= immediate_in;
            rs1_out         <= rs1_in;
            rs2_out         <= rs2_in;
            rd_out          <= rd_in;
            funct3_out      <= funct3_in;
            ALUControl_out  <= ALUControl_in;

            RegWrite_out    <= RegWrite_in;
            MemRead_out     <= MemRead_in;
            MemWrite_out    <= MemWrite_in;
            MemToReg_out    <= MemToReg_in;
            ALUSrc_out      <= ALUSrc_in;
            Branch_out      <= Branch_in;
        end
    end

endmodule
