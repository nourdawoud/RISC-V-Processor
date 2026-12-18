`timescale 1ns/1ps

module RegisterFile_tb;

    reg clk;
    reg reset;
    reg RegWrite;
    reg [4:0] rs1;
    reg [4:0] rs2;
    reg [4:0] rd;
    reg [63:0] write_data;

    wire [63:0] read_data1;
    wire [63:0] read_data2;

    // Instantiate the Register File module
    RegisterFile uut (
        .clk(clk),
        .reset(reset),
        .RegWrite(RegWrite),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .write_data(write_data),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // Generate clock with 10ns period
    always #5 clk = ~clk;

    // Generate waveform dump
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, RegisterFile_tb);
    end

    initial begin

        // Initialize all inputs
        clk = 1'b0;
        reset = 1'b1;
        RegWrite = 1'b0;
        rs1 = 5'd0;
        rs2 = 5'd0;
        rd = 5'd0;
        write_data = 64'd0;

        $display("========================================");
        $display("Register File Testbench Started");
        $display("========================================");

        // Apply synchronous reset to initialize all registers.
        @(posedge clk);
        #1;
        reset = 1'b0;

        // Test Case 1: Verify that x0 always reads as zero
        #1;
        if (read_data1 === 64'd0)
            $display("PASS: x0 reads as 0");
        else
            $display("FAIL: x0 is not 0");

        // Test Case 2: Write data into x5 and read it through Read Port 1
        @(negedge clk);
        RegWrite = 1'b1;
        rd = 5'd5;
        write_data = 64'h0000_0000_0000_1234;

        @(posedge clk);
        #1;
        rs1 = 5'd5;
        #1;

        if (read_data1 === 64'h0000_0000_0000_1234)
            $display("PASS: x5 write/read");
        else
            $display("FAIL: x5 write/read - got %h", read_data1);

        // Test Case 3: Write a 64-bit value into x10 and read it through Read Port 2
        @(negedge clk);
        rd = 5'd10;
        write_data = 64'hDEAD_BEEF_1234_5678;

        @(posedge clk);
        #1;
        rs2 = 5'd10;
        #1;

        if (read_data2 === 64'hDEAD_BEEF_1234_5678)
            $display("PASS: x10 write/read");
        else
            $display("FAIL: x10 write/read - got %h", read_data2);

        // Test Case 4: Verify that both asynchronous read ports work simultaneously
        rs1 = 5'd5;
        rs2 = 5'd10;
        #1;

        if ((read_data1 === 64'h0000_0000_0000_1234) &&
            (read_data2 === 64'hDEAD_BEEF_1234_5678))
            $display("PASS: two asynchronous read ports");
        else
            $display("FAIL: two asynchronous read ports");

        // Test Case 5: Verify that writing to x0 is not allowed
        @(negedge clk);
        rd = 5'd0;
        write_data = 64'hFFFF_FFFF_FFFF_FFFF;
        RegWrite = 1'b1;

        @(posedge clk);
        #1;
        rs1 = 5'd0;
        #1;

        if (read_data1 === 64'd0)
            $display("PASS: x0 cannot be written");
        else
            $display("FAIL: x0 was modified - got %h", read_data1);

        // Test Case 6: Verify that no write occurs when RegWrite is disabled
        @(negedge clk);
        RegWrite = 1'b0;
        rd = 5'd5;
        write_data = 64'hFFFF_FFFF_FFFF_FFFF;

        @(posedge clk);
        #1;
        rs1 = 5'd5;
        #1;

        if (read_data1 === 64'h0000_0000_0000_1234)
            $display("PASS: RegWrite disabled prevents writing");
        else
            $display("FAIL: Register changed when RegWrite = 0 - got %h", read_data1);

        // Test Case 7: Verify that an existing register value can be overwritten
        @(negedge clk);
        RegWrite = 1'b1;
        rd = 5'd5;
        write_data = 64'h0000_0000_0000_ABCD;

        @(posedge clk);
        #1;
        rs1 = 5'd5;
        #1;

        if (read_data1 === 64'h0000_0000_0000_ABCD)
            $display("PASS: Register overwrite");
        else
            $display("FAIL: Register overwrite - got %h", read_data1);

        // Test Case 8: Verify asynchronous read without waiting for a clock edge
        @(negedge clk);
        rs1 = 5'd10;
        #1;

        if (read_data1 === 64'hDEAD_BEEF_1234_5678)
            $display("PASS: asynchronous read without clock edge");
        else
            $display("FAIL: asynchronous read - got %h", read_data1);

        // Test Case 9: Verify writing to and reading from the last register (x31)
        @(negedge clk);
        rd = 5'd31;
        write_data = 64'h1234_5678_ABCD_EF01;

        @(posedge clk);
        #1;
        rs2 = 5'd31;
        #1;

        if (read_data2 === 64'h1234_5678_ABCD_EF01)
            $display("PASS: x31 boundary register write/read");
        else
            $display("FAIL: x31 write/read - got %h", read_data2);

        $display("========================================");
        $display("Register File Testbench Finished");
        $display("========================================");

        $finish;
    end

endmodule
