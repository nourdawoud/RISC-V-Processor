`timescale 1ns/1ps

module ImmediateGenerator (
    input  wire [31:0] instruction,
    input  wire [1:0]  imm_type,
    output reg  [63:0] immediate
);

    // 00 = I-Type
    // 01 = S-Type
    // 10 = B-Type
    // 11 = Shift-Type

    always @(*) begin
        case (imm_type)

            // I-Type: addi, andi, ori, xori, ld
            2'b00: begin
                immediate = {{52{instruction[31]}}, instruction[31:20]};
            end

            // S-Type: sd
            2'b01: begin
                immediate = {
                    {52{instruction[31]}},
                    instruction[31:25],
                    instruction[11:7]
                };
            end

            // B-Type: beq
            2'b10: begin
                immediate = {
                    {51{instruction[31]}},
                    instruction[31],
                    instruction[7],
                    instruction[30:25],
                    instruction[11:8],
                    1'b0
                };
            end

            // Shift-Type: slli, srli
            // RV64 shamt = instruction[25:20]
            2'b11: begin
                immediate = {58'd0, instruction[25:20]};
            end

            default: begin
                immediate = 64'd0;
            end

        endcase
    end

endmodule
