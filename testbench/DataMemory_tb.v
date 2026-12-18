`timescale 1ns/1ps

module DataMemory_tb;

    reg clk;
    reg MemRead;
    reg MemWrite;
    reg [63:0] address;
    reg [63:0] write_data;

    wire [63:0] read_data;

    integer pass_count = 0;
    integer fail_count = 0;

    // Instantiate DataMemory
    DataMemory uut (
        .clk(clk),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .address(address),
        .write_data(write_data),
        .read_data(read_data)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Check task
    task check_result;
        input [63:0] expected;
        input [200*8:1] test_name;
        begin
            if (read_data === expected) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s | Expected: %h | Got: %h",
                         test_name, expected, read_data);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("DataMemory_tb.vcd");
        $dumpvars(0, DataMemory_tb);

        // Initial values
        MemRead = 0;
        MemWrite = 0;
        address = 64'd0;
        write_data = 64'd0;

        #10;

        // Test 1: Read from initialized memory
        MemRead = 1;
        #1;
        check_result(64'd0, "Read initialized memory");

        // Test 2: Write data to address 0
        MemRead = 0;
        MemWrite = 1;
        address = 64'd0;
        write_data = 64'h0000_0000_0000_1234;

        @(posedge clk);
        #1;

        MemWrite = 0;
        MemRead = 1;
        #1;
        check_result(64'h0000_0000_0000_1234,
                     "Write data to address 0");

        // Test 3: Read written data from address 0
        #1;
        check_result(64'h0000_0000_0000_1234,
                     "Read written data from address 0");

        // Test 4: Write data to address 8
        MemRead = 0;
        MemWrite = 1;
        address = 64'd8;
        write_data = 64'hABCD_EF01_2345_6789;

        @(posedge clk);
        #1;

        MemWrite = 0;
        MemRead = 1;
        #1;
        check_result(64'hABCD_EF01_2345_6789,
                     "Write data to address 8");

        // Test 5: Read written data from address 8
        #1;
        check_result(64'hABCD_EF01_2345_6789,
                     "Read written data from address 8");

        // Test 6: MemRead disabled
        MemRead = 0;
        #1;
        check_result(64'd0, "Read disabled");

        // Test 7: Write disabled
        address = 64'd0;
        write_data = 64'hFFFF_FFFF_FFFF_FFFF;
        MemWrite = 0;

        @(posedge clk);
        #1;

        MemRead = 1;
        #1;
        check_result(64'h0000_0000_0000_1234,
                     "No write when MemWrite is disabled");

        // Test 8: Unaligned address read
        address = 64'd1;
        #1;
        check_result(64'd0, "Unaligned address read");

        // Test 9: Unaligned address write should be ignored
        MemRead = 0;
        MemWrite = 1;
        address = 64'd1;
        write_data = 64'h9999_9999_9999_9999;

        @(posedge clk);
        #1;

        // Check original address was not modified
        MemWrite = 0;
        MemRead = 1;
        address = 64'd0;
        #1;
        check_result(64'h0000_0000_0000_1234,
                     "Unaligned write ignored");

        // Test 10: Address outside memory range
        address = 64'd8192;
        #1;
        check_result(64'd0, "Out of range address read");

        // Final results
        $display("--------------------------------");
        $display("TEST SUMMARY");
        $display("Passed: %0d", pass_count);
        $display("Failed: %0d", fail_count);
        $display("--------------------------------");

        $finish;
    end

endmodule
