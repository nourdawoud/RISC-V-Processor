`timescale 1ns/1ps

module MEM_WB_Register_tb;

    reg clk, reset;
    reg [63:0] alu_result_in, memory_read_data_in;
    reg [4:0] rd_in;
    reg RegWrite_in, MemToReg_in;

    wire [63:0] alu_result_out, memory_read_data_out;
    wire [4:0] rd_out;
    wire RegWrite_out, MemToReg_out;

    integer pass_count, fail_count;

    MEM_WB_Register uut (
        .clk(clk), .reset(reset),
        .alu_result_in(alu_result_in),
        .memory_read_data_in(memory_read_data_in),
        .rd_in(rd_in),
        .RegWrite_in(RegWrite_in), .MemToReg_in(MemToReg_in),
        .alu_result_out(alu_result_out),
        .memory_read_data_out(memory_read_data_out),
        .rd_out(rd_out), .RegWrite_out(RegWrite_out),
        .MemToReg_out(MemToReg_out)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("MEM_WB_Register_tb.vcd");
        $dumpvars(0, MEM_WB_Register_tb);

        clk=0; reset=1; alu_result_in=64'd15;
        memory_read_data_in=64'hABCDEF; rd_in=5'd10;
        RegWrite_in=1; MemToReg_in=1;
        pass_count=0; fail_count=0;

        @(posedge clk); #1;
        if (RegWrite_out===0 && rd_out===0) pass_count=pass_count+1;
        else begin $display("FAIL: reset"); fail_count=fail_count+1; end

        @(negedge clk); reset=0;
        @(posedge clk); #1;
        if (alu_result_out===64'd15 &&
            memory_read_data_out===64'hABCDEF &&
            rd_out===5'd10 && RegWrite_out===1'b1 &&
            MemToReg_out===1'b1) begin
            $display("PASS: captures WB data and destination");
            pass_count=pass_count+1;
        end else begin $display("FAIL: capture"); fail_count=fail_count+1; end

        $display("MEM/WB SUMMARY: %0d passed, %0d failed",pass_count,fail_count);
        $finish;
    end

endmodule
