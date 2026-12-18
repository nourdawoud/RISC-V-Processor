`timescale 1ns/1ps

module ForwardingUnit_tb;

    reg [4:0] ex_rs1, ex_rs2;
    reg ex_mem_regwrite, ex_mem_memread;
    reg [4:0] ex_mem_rd;
    reg mem_wb_regwrite;
    reg [4:0] mem_wb_rd;
    wire [1:0] forward_a, forward_b;

    integer pass_count, fail_count;

    ForwardingUnit uut (
        .ex_rs1(ex_rs1), .ex_rs2(ex_rs2),
        .ex_mem_regwrite(ex_mem_regwrite),
        .ex_mem_memread(ex_mem_memread),
        .ex_mem_rd(ex_mem_rd),
        .mem_wb_regwrite(mem_wb_regwrite),
        .mem_wb_rd(mem_wb_rd),
        .forward_a(forward_a), .forward_b(forward_b)
    );

    task check_forward;
        input [1:0] expected_a;
        input [1:0] expected_b;
        input [160*8:1] test_name;
        begin
            #1;
            if (forward_a===expected_a && forward_b===expected_b) begin
                $display("PASS: %0s",test_name);
                pass_count=pass_count+1;
            end else begin
                $display("FAIL: %0s | A expected=%b actual=%b | B expected=%b actual=%b",
                         test_name,expected_a,forward_a,expected_b,forward_b);
                fail_count=fail_count+1;
            end
        end
    endtask

    initial begin
        $dumpfile("ForwardingUnit_tb.vcd");
        $dumpvars(0,ForwardingUnit_tb);

        pass_count=0; fail_count=0;
        ex_rs1=5'd5; ex_rs2=5'd6;
        ex_mem_regwrite=1; ex_mem_memread=0; ex_mem_rd=5'd5;
        mem_wb_regwrite=1; mem_wb_rd=5'd6;
        check_forward(2'b10,2'b01,"EX/MEM forwards A; MEM/WB forwards B");

        ex_mem_rd=5'd6; mem_wb_rd=5'd5;
        check_forward(2'b01,2'b10,"EX/MEM has priority over MEM/WB");

        ex_mem_memread=1; ex_mem_rd=5'd5; mem_wb_rd=5'd5;
        check_forward(2'b01,2'b10,"Load in EX/MEM is not forwarded as ALU data");

        ex_mem_regwrite=0; mem_wb_regwrite=0;
        check_forward(2'b00,2'b00,"No dependency uses captured register values");

        $display("FORWARDING UNIT SUMMARY: %0d passed, %0d failed",pass_count,fail_count);
        $finish;
    end

endmodule
