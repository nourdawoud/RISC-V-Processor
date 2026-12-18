`timescale 1ns/1ps

module InstructionMemory #(
    parameter DEPTH = 256,
    parameter PROGRAM_WORDS = 22,
    parameter INIT_FILE = "instructions.mem"
)(
    input  wire [63:0] address,
    output reg  [31:0] instruction
);

    localparam NOP = 32'h00000013;

    reg [31:0] memory [0:DEPTH-1];
    integer i;

    // Initialize unused locations with NOP instructions,
    // then load the program from the memory file.
    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            memory[i] = NOP;

        if (PROGRAM_WORDS > 0 && PROGRAM_WORDS <= DEPTH)
            $readmemh(INIT_FILE, memory, 0, PROGRAM_WORDS-1);
    end

    // PC is a byte address. Each instruction occupies 4 bytes.
    // Therefore, the word index is address divided by 4.
    always @(*) begin
        if (address[1:0] != 2'b00 || address[63:32] != 32'd0)
            instruction = NOP;
        else if (address[31:2] < DEPTH)
            instruction = memory[address[31:2]];
        else
            instruction = NOP;
    end

endmodule
