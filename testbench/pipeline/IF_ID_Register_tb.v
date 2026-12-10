`timescale 1ns/1ps

module IF_ID_Register_tb;

    reg clk;
    reg reset;
    reg [63:0] pc_in;
    reg [31:0] instruction_in;
    wire [63:0] pc_out;
    wire [31:0] instruction_out;
    integer errors;

    IF_ID_Register uut (
        .clk(clk),
        .reset(reset),
        .pc_in(pc_in),
        .instruction_in(instruction_in),
        .pc_out(pc_out),
        .instruction_out(instruction_out)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("IF_ID_Register_tb.vcd");
        $dumpvars(0, IF_ID_Register_tb);
    end

    initial begin
        clk = 1'b0;
        reset = 1'b1;
        pc_in = 64'd0;
        instruction_in = 32'd0;
        errors = 0;

        @(posedge clk);
        #1;
        if (pc_out !== 64'd0 || instruction_out !== 32'd0) begin
            $display("FAIL: reset values");
            errors = errors + 1;
        end else begin
            $display("PASS: reset values");
        end

        reset = 1'b0;
        pc_in = 64'h0000_0000_0000_1000;
        instruction_in = 32'h00A0_0093;
        @(posedge clk);
        #1;
        if (pc_out !== 64'h0000_0000_0000_1000 || instruction_out !== 32'h00A0_0093) begin
            $display("FAIL: first IF/ID capture");
            errors = errors + 1;
        end else begin
            $display("PASS: first IF/ID capture");
        end

        pc_in = 64'h0000_0000_0000_1004;
        instruction_in = 32'h0020_81B3;
        #1;
        if (pc_out !== 64'h0000_0000_0000_1000 || instruction_out !== 32'h00A0_0093) begin
            $display("FAIL: outputs changed between clock edges");
            errors = errors + 1;
        end else begin
            $display("PASS: outputs hold between clock edges");
        end

        @(posedge clk);
        #1;
        if (pc_out !== 64'h0000_0000_0000_1004 || instruction_out !== 32'h0020_81B3) begin
            $display("FAIL: second IF/ID capture");
            errors = errors + 1;
        end else begin
            $display("PASS: second IF/ID capture");
        end

        if (errors == 0)
            $display("IF/ID REGISTER TESTS PASSED");
        else
            $display("IF/ID REGISTER TESTS FAILED: %0d error(s)", errors);

        #10;
        $finish;
    end

endmodule
