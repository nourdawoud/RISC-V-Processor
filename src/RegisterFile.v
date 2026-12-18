`timescale 1ns/1ps

module RegisterFile (
    input  wire        clk,
    input  wire        reset,
    input  wire        RegWrite,
    input  wire [4:0]  rs1,
    input  wire [4:0]  rs2,
    input  wire [4:0]  rd,
    input  wire [63:0] write_data,
    output wire [63:0] read_data1,
    output wire [63:0] read_data2
);

    reg [63:0] registers [0:31];
    integer i;

    assign read_data1 = (rs1 == 5'd0) ? 64'd0 : registers[rs1];
    assign read_data2 = (rs2 == 5'd0) ? 64'd0 : registers[rs2];

    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 32; i = i + 1)
                registers[i] <= 64'd0;
        end
        else if (RegWrite && (rd != 5'd0)) begin
            registers[rd] <= write_data;
        end
    end

endmodule
