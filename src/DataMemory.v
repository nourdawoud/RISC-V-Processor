`timescale 1ns/1ps

module DataMemory (
    input  wire        clk,
    input  wire        MemRead,
    input  wire        MemWrite,
    input  wire [63:0] address,
    input  wire [63:0] write_data,
    output wire [63:0] read_data
);

    
    // 1024 words x 64 bits = 8 KB
    reg [63:0] memory [0:1023];

    integer i;

    // Initialize memory to zero
    initial begin
        for (i = 0; i < 1024; i = i + 1) begin
            memory[i] = 64'd0;
        end
    end

    // Convert byte address to word index.
    // Each word contains 8 bytes (64 bits).
    wire [9:0] word_address;
    assign word_address = address[12:3];

    // Check 8-byte alignment and memory range.
    wire valid_address;
    assign valid_address =
        (address[2:0] == 3'b000) &&
        (address[63:13] == 51'd0);

    // Asynchronous read (LD)
    assign read_data =
        (MemRead && valid_address)
        ? memory[word_address]
        : 64'd0;

    // Synchronous write (SD)
    always @(posedge clk) begin
        if (MemWrite && valid_address) begin
            memory[word_address] <= write_data;
        end
    end

endmodule
