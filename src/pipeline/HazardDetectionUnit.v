`timescale 1ns/1ps

module HazardDetectionUnit (
    input  wire       id_ex_memread,
    input  wire [4:0] id_ex_rd,

    input  wire       if_id_uses_rs1,
    input  wire       if_id_uses_rs2,
    input  wire [4:0] if_id_rs1,
    input  wire [4:0] if_id_rs2,

    output wire       stall
);

    // A load's data is not ready for the immediately following EX stage.
    // Hold the PC and IF/ID register for one cycle and inject a bubble into ID/EX.
    assign stall = id_ex_memread &&
                   (id_ex_rd != 5'd0) &&
                   ((if_id_uses_rs1 && (id_ex_rd == if_id_rs1)) ||
                    (if_id_uses_rs2 && (id_ex_rd == if_id_rs2)));

endmodule
