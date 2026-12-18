`timescale 1ns/1ps

module ForwardingUnit (
    input  wire [4:0] ex_rs1,
    input  wire [4:0] ex_rs2,

    input  wire       ex_mem_regwrite,
    input  wire       ex_mem_memread,
    input  wire [4:0] ex_mem_rd,

    input  wire       mem_wb_regwrite,
    input  wire [4:0] mem_wb_rd,

    output reg [1:0]  forward_a,
    output reg [1:0]  forward_b
);

    // 00: value captured from Register File
    // 10: forward from EX/MEM (ALU result only)
    // 01: forward from MEM/WB (write-back value)

    always @(*) begin
        forward_a = 2'b00;
        forward_b = 2'b00;

        // EX/MEM has priority over MEM/WB. A load in EX/MEM is excluded
        // because its loaded value is not available until MEM/WB.
        if (ex_mem_regwrite && !ex_mem_memread &&
            (ex_mem_rd != 5'd0) && (ex_mem_rd == ex_rs1))
            forward_a = 2'b10;
        else if (mem_wb_regwrite &&
                 (mem_wb_rd != 5'd0) && (mem_wb_rd == ex_rs1))
            forward_a = 2'b01;

        if (ex_mem_regwrite && !ex_mem_memread &&
            (ex_mem_rd != 5'd0) && (ex_mem_rd == ex_rs2))
            forward_b = 2'b10;
        else if (mem_wb_regwrite &&
                 (mem_wb_rd != 5'd0) && (mem_wb_rd == ex_rs2))
            forward_b = 2'b01;
    end

endmodule
