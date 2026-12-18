`timescale 1ns/1ps

module IF_ID_Register (
    input  wire        clk,
    input  wire        reset,
    input  wire [63:0] pc_in,
    input  wire [31:0] instruction_in,
    output reg  [63:0] pc_out,
    output reg  [31:0] instruction_out
);

    always @(posedge clk) begin
        if (reset) begin
            pc_out <= 64'd0;
            instruction_out <= 32'd0;
        end else begin
            pc_out <= pc_in;
            instruction_out <= instruction_in;
        end
    end

endmodule
