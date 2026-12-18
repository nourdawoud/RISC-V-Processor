`timescale 1ns/1ps

module IF_ID_Register_tb;

    reg clk;
    reg reset;
    reg enable;
    reg flush;
    reg [63:0] pc_in;
    reg [31:0] instruction_in;
    wire [63:0] pc_out;
    wire [31:0] instruction_out;

    integer pass_count;
    integer fail_count;

    localparam NOP = 32'h00000013;

    IF_ID_Register uut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .flush(flush),
        .pc_in(pc_in),
        .instruction_in(instruction_in),
        .pc_out(pc_out),
        .instruction_out(instruction_out)
    );

    always #5 clk = ~clk;

    task check_values;
        input [63:0] expected_pc;
        input [31:0] expected_instruction;
        input [200*8:1] test_name;
        begin
            if (pc_out === expected_pc &&
                instruction_out === expected_instruction) begin
                pass_count = pass_count + 1;
                $display("PASS: %0s", test_name);
            end else begin
                fail_count = fail_count + 1;
                $display("FAIL: %0s | PC expected=%h actual=%h | instruction expected=%h actual=%h",
                         test_name, expected_pc, pc_out,
                         expected_instruction, instruction_out);
            end
        end
    endtask

    initial begin
        $dumpfile("IF_ID_Register_tb.vcd");
        $dumpvars(0, IF_ID_Register_tb);

        clk = 1'b0;
        reset = 1'b1;
        enable = 1'b0;
        flush = 1'b0;
        pc_in = 64'd0;
        instruction_in = NOP;
        pass_count = 0;
        fail_count = 0;

        // Reset inserts a harmless NOP.
        @(posedge clk);
        #1;
        check_values(64'd0, NOP, "Reset clears PC and inserts NOP");

        // Capture a fetched instruction.
        @(negedge clk);
        reset = 1'b0;
        enable = 1'b1;
        pc_in = 64'h1000;
        instruction_in = 32'h00A00093;
        @(posedge clk);
        #1;
        check_values(64'h1000, 32'h00A00093, "Capture instruction");

        // Disable enable to model a stall; outputs must hold.
        @(negedge clk);
        enable = 1'b0;
        pc_in = 64'h1004;
        instruction_in = 32'h002081B3;
        @(posedge clk);
        #1;
        check_values(64'h1000, 32'h00A00093, "Hold values during stall");

        // Flush takes priority and injects a NOP bubble.
        @(negedge clk);
        enable = 1'b1;
        flush = 1'b1;
        pc_in = 64'h1008;
        instruction_in = 32'h003101B3;
        @(posedge clk);
        #1;
        check_values(64'd0, NOP, "Flush inserts NOP bubble");

        // Normal capture resumes after the flush.
        @(negedge clk);
        flush = 1'b0;
        pc_in = 64'h100C;
        instruction_in = 32'h00418233;
        @(posedge clk);
        #1;
        check_values(64'h100C, 32'h00418233, "Capture resumes after flush");

        $display("--------------------------------------");
        $display("IF/ID REGISTER TEST SUMMARY");
        $display("Passed: %0d", pass_count);
        $display("Failed: %0d", fail_count);
        $display("--------------------------------------");

        $finish;
    end

endmodule
