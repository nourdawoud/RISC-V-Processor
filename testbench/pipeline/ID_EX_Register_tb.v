`timescale 1ns/1ps

module ID_EX_Register_tb;

    reg clk, reset, flush;
    reg [63:0] pc_in, rs1_value_in, rs2_value_in, immediate_in;
    reg [4:0] rs1_in, rs2_in, rd_in;
    reg [2:0] funct3_in;
    reg [3:0] ALUControl_in;
    reg RegWrite_in, MemRead_in, MemWrite_in, MemToReg_in, ALUSrc_in, Branch_in;

    wire [63:0] pc_out, rs1_value_out, rs2_value_out, immediate_out;
    wire [4:0] rs1_out, rs2_out, rd_out;
    wire [2:0] funct3_out;
    wire [3:0] ALUControl_out;
    wire RegWrite_out, MemRead_out, MemWrite_out, MemToReg_out, ALUSrc_out, Branch_out;

    integer pass_count, fail_count;

    ID_EX_Register uut (
        .clk(clk), .reset(reset), .flush(flush),
        .pc_in(pc_in), .rs1_value_in(rs1_value_in),
        .rs2_value_in(rs2_value_in), .immediate_in(immediate_in),
        .rs1_in(rs1_in), .rs2_in(rs2_in), .rd_in(rd_in),
        .funct3_in(funct3_in), .ALUControl_in(ALUControl_in),
        .RegWrite_in(RegWrite_in), .MemRead_in(MemRead_in),
        .MemWrite_in(MemWrite_in), .MemToReg_in(MemToReg_in),
        .ALUSrc_in(ALUSrc_in), .Branch_in(Branch_in),
        .pc_out(pc_out), .rs1_value_out(rs1_value_out),
        .rs2_value_out(rs2_value_out), .immediate_out(immediate_out),
        .rs1_out(rs1_out), .rs2_out(rs2_out), .rd_out(rd_out),
        .funct3_out(funct3_out), .ALUControl_out(ALUControl_out),
        .RegWrite_out(RegWrite_out), .MemRead_out(MemRead_out),
        .MemWrite_out(MemWrite_out), .MemToReg_out(MemToReg_out),
        .ALUSrc_out(ALUSrc_out), .Branch_out(Branch_out)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("ID_EX_Register_tb.vcd");
        $dumpvars(0, ID_EX_Register_tb);

        clk=0; reset=1; flush=0;
        pc_in=64'h1000; rs1_value_in=64'd5; rs2_value_in=64'd3;
        immediate_in=64'd8; rs1_in=5'd1; rs2_in=5'd2; rd_in=5'd3;
        funct3_in=3'b000; ALUControl_in=4'b0010;
        RegWrite_in=1; MemRead_in=0; MemWrite_in=0;
        MemToReg_in=0; ALUSrc_in=0; Branch_in=0;
        pass_count=0; fail_count=0;

        @(posedge clk); #1;
        if (RegWrite_out===0 && MemRead_out===0 && MemWrite_out===0)
            pass_count=pass_count+1;
        else begin $display("FAIL: reset controls"); fail_count=fail_count+1; end

        @(negedge clk); reset=0;
        @(posedge clk); #1;
        if (pc_out===64'h1000 && rs1_value_out===64'd5 &&
            rs2_value_out===64'd3 && immediate_out===64'd8 &&
            rs1_out===5'd1 && rs2_out===5'd2 && rd_out===5'd3 &&
            ALUControl_out===4'b0010 && RegWrite_out===1'b1) begin
            $display("PASS: captures ID values and controls");
            pass_count=pass_count+1;
        end else begin $display("FAIL: capture"); fail_count=fail_count+1; end

        @(negedge clk); flush=1;
        @(posedge clk); #1;
        if (RegWrite_out===0 && MemRead_out===0 && MemWrite_out===0 &&
            Branch_out===0 && rd_out===0) begin
            $display("PASS: flush inserts bubble");
            pass_count=pass_count+1;
        end else begin $display("FAIL: flush"); fail_count=fail_count+1; end

        $display("ID/EX SUMMARY: %0d passed, %0d failed",pass_count,fail_count);
        $finish;
    end

endmodule
