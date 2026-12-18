`timescale 1ns/1ps

module EX_MEM_Register (
    input  wire        clk,
    input  wire        reset,

    input  wire [63:0] pc_in,
    input  wire [63:0] alu_result_in,
    input  wire [63:0] store_data_in,
    input  wire [4:0]  rd_in,

    input  wire        RegWrite_in,
    input  wire        MemRead_in,
    input  wire        MemWrite_in,
    input  wire        MemToReg_in,

    output reg [63:0]  pc_out,
    output reg [63:0]  alu_result_out,
    output reg [63:0]  store_data_out,
    output reg [4:0]   rd_out,

    output reg         RegWrite_out,
    output reg         MemRead_out,
    output reg         MemWrite_out,
    output reg         MemToReg_out
);

    always @(posedge clk) begin
        if (reset) begin
            pc_out          <= 64'd0;
            alu_result_out  <= 64'd0;
            store_data_out  <= 64'd0;
            rd_out          <= 5'd0;
            RegWrite_out    <= 1'b0;
            MemRead_out     <= 1'b0;
            MemWrite_out    <= 1'b0;
            MemToReg_out    <= 1'b0;
        end else begin
            pc_out          <= pc_in;
            alu_result_out  <= alu_result_in;
            store_data_out  <= store_data_in;
            rd_out          <= rd_in;
            RegWrite_out    <= RegWrite_in;
            MemRead_out     <= MemRead_in;
            MemWrite_out    <= MemWrite_in;
            MemToReg_out    <= MemToReg_in;
        end
    end

endmodule
