`timescale 1ns/1ps

module PC (
    input  wire        clk,
    input  wire        reset,
    input  wire [63:0] next_pc,
    output reg  [63:0] pc
);

    always @(posedge clk) begin
        if (reset)
            pc <= 64'd0;
        else
            pc <= next_pc;
    end

endmodule
