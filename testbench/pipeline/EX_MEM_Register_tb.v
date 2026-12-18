`timescale 1ns/1ps

module EX_MEM_Register_tb;

    reg clk, reset;
    reg [63:0] pc_in, alu_result_in, store_data_in;
    reg [4:0] rd_in;
    reg RegWrite_in, MemRead_in, MemWrite_in, MemToReg_in;

    wire [63:0] pc_out, alu_result_out, store_data_out;
    wire [4:0] rd_out;
    wire RegWrite_out, MemRead_out, MemWrite_out, MemToReg_out;

    integer pass_count, fail_count;

    EX_MEM_Register uut (
        .clk(clk), .reset(reset),
        .pc_in(pc_in), .alu_result_in(alu_result_in),
        .store_data_in(store_data_in), .rd_in(rd_in),
        .RegWrite_in(RegWrite_in), .MemRead_in(MemRead_in),
        .MemWrite_in(MemWrite_in), .MemToReg_in(MemToReg_in),
        .pc_out(pc_out), .alu_result_out(alu_result_out),
        .store_data_out(store_data_out), .rd_out(rd_out),
        .RegWrite_out(RegWrite_out), .MemRead_out(MemRead_out),
        .MemWrite_out(MemWrite_out), .MemToReg_out(MemToReg_out)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("EX_MEM_Register_tb.vcd");
        $dumpvars(0, EX_MEM_Register_tb);

        clk=0; reset=1;
        pc_in=64'h20; alu_result_in=64'h100;
        store_data_in=64'h12345678; rd_in=5'd8;
        RegWrite_in=0; MemRead_in=0; MemWrite_in=1; MemToReg_in=0;
        pass_count=0; fail_count=0;

        @(posedge clk); #1;
        if (MemWrite_out===0 && RegWrite_out===0)
            pass_count=pass_count+1;
        else begin $display("FAIL: reset"); fail_count=fail_count+1; end

        @(negedge clk); reset=0;
        @(posedge clk); #1;
        if (pc_out===64'h20 && alu_result_out===64'h100 &&
            store_data_out===64'h12345678 && rd_out===5'd8 &&
            MemWrite_out===1'b1 && RegWrite_out===1'b0) begin
            $display("PASS: captures EX results and memory controls");
            pass_count=pass_count+1;
        end else begin $display("FAIL: capture"); fail_count=fail_count+1; end

        $display("EX/MEM SUMMARY: %0d passed, %0d failed",pass_count,fail_count);
        $finish;
    end

endmodule
