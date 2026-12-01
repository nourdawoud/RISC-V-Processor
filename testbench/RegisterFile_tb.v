`timescale 1ns/1ps

module RegisterFile_tb;
    reg clk;
    reg RegWrite;
    reg [4:0] rs1;
    reg [4:0] rs2;
    reg [4:0] rd;
    reg [63:0] write_data;
    wire [63:0] read_data1;
    wire [63:0] read_data2;

    RegisterFile uut (
        .clk(clk), .RegWrite(RegWrite), .rs1(rs1), .rs2(rs2), .rd(rd),
        .write_data(write_data), .read_data1(read_data1), .read_data2(read_data2)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, RegisterFile_tb);
    end

    initial begin
        clk = 1'b0;
        RegWrite = 1'b0;
        rs1 = 5'd0;
        rs2 = 5'd0;
        rd = 5'd0;
        write_data = 64'd0;

        $display("========================================");
        $display("Register File Testbench Started");
        $display("========================================");

        #1;
        if (read_data1 === 64'd0) $display("PASS: x0 reads as 0");
        else $display("FAIL: x0 is not 0");

        @(negedge clk);
        RegWrite = 1'b1;
        rd = 5'd5;
        write_data = 64'h0000_0000_0000_1234;
        @(posedge clk);
        #1;
        rs1 = 5'd5;
        #1;
        if (read_data1 === 64'h0000_0000_0000_1234) $display("PASS: x5 write/read");
        else $display("FAIL: x5 write/read - got %h", read_data1);

        @(negedge clk);
        rd = 5'd10;
        write_data = 64'hDEAD_BEEF_1234_5678;
        @(posedge clk);
        #1;
        rs2 = 5'd10;
        #1;
        if (read_data2 === 64'hDEAD_BEEF_1234_5678) $display("PASS: x10 write/read");
        else $display("FAIL: x10 write/read - got %h", read_data2);

        rs1 = 5'd5;
        rs2 = 5'd10;
        #1;
        if ((read_data1 === 64'h0000_0000_0000_1234) &&
            (read_data2 === 64'hDEAD_BEEF_1234_5678))
            $display("PASS: two asynchronous read ports");
        else $display("FAIL: two asynchronous read ports");

        @(negedge clk);
        rd = 5'd0;
        write_data = 64'hFFFF_FFFF_FFFF_FFFF;
        RegWrite = 1'b1;
        @(posedge clk);
        #1;
        rs1 = 5'd0;
        #1;
        if (read_data1 === 64'd0) $display("PASS: x0 cannot be written");
        else $display("FAIL: x0 was modified - got %h", read_data1);

        $display("========================================");
        $display("Register File Testbench Finished");
        $display("========================================");
        $finish;
    end
endmodule
