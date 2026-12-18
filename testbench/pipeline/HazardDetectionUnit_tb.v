`timescale 1ns/1ps

module HazardDetectionUnit_tb;

    reg id_ex_memread;
    reg [4:0] id_ex_rd;
    reg if_id_uses_rs1, if_id_uses_rs2;
    reg [4:0] if_id_rs1, if_id_rs2;
    wire stall;

    integer pass_count, fail_count;

    HazardDetectionUnit uut (
        .id_ex_memread(id_ex_memread),
        .id_ex_rd(id_ex_rd),
        .if_id_uses_rs1(if_id_uses_rs1),
        .if_id_uses_rs2(if_id_uses_rs2),
        .if_id_rs1(if_id_rs1),
        .if_id_rs2(if_id_rs2),
        .stall(stall)
    );

    task check_stall;
        input expected;
        input [160*8:1] test_name;
        begin
            #1;
            if (stall===expected) begin
                $display("PASS: %0s",test_name);
                pass_count=pass_count+1;
            end else begin
                $display("FAIL: %0s | expected=%b actual=%b",test_name,expected,stall);
                fail_count=fail_count+1;
            end
        end
    endtask

    initial begin
        $dumpfile("HazardDetectionUnit_tb.vcd");
        $dumpvars(0,HazardDetectionUnit_tb);

        pass_count=0; fail_count=0;
        id_ex_memread=1; id_ex_rd=5'd4;
        if_id_uses_rs1=1; if_id_uses_rs2=0;
        if_id_rs1=5'd4; if_id_rs2=5'd0;
        check_stall(1'b1,"Load-use dependency on rs1");

        if_id_uses_rs1=0; if_id_uses_rs2=1;
        if_id_rs1=5'd0; if_id_rs2=5'd4;
        check_stall(1'b1,"Load-use dependency on rs2");

        if_id_uses_rs1=0; if_id_uses_rs2=0;
        check_stall(1'b0,"Unused source fields do not stall");

        if_id_uses_rs1=1; if_id_uses_rs2=0;
        id_ex_rd=5'd0; if_id_rs1=5'd0;
        check_stall(1'b0,"Load to x0 does not stall");

        id_ex_rd=5'd4; id_ex_memread=0; if_id_rs1=5'd4;
        check_stall(1'b0,"Non-load instruction does not trigger load-use stall");

        $display("HAZARD UNIT SUMMARY: %0d passed, %0d failed",pass_count,fail_count);
        $finish;
    end

endmodule
