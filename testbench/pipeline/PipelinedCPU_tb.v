`timescale 1ns/1ps

module PipelinedCPU_tb;

    reg clk;
    reg reset;

    wire [63:0] pc_out;
    wire [63:0] if_id_pc_out;
    wire [31:0] if_id_instruction_out;
    wire [63:0] ex_alu_result_out;
    wire [63:0] wb_writeback_data_out;
    wire [4:0] wb_rd_out;
    wire wb_regwrite_out;
    wire stall_out;
    wire branch_taken_out;
    wire [1:0] forward_a_out;
    wire [1:0] forward_b_out;

    integer pass_count;
    integer fail_count;
    integer cycle;

    reg saw_stall;
    reg saw_branch;
    reg saw_forwarding;

    PipelinedCPU #(
        .IMEM_DEPTH(256),
        .PROGRAM_WORDS(9),
        .IMEM_FILE("instructions.mem")
    ) dut (
        .clk(clk),
        .reset(reset),
        .pc_out(pc_out),
        .if_id_pc_out(if_id_pc_out),
        .if_id_instruction_out(if_id_instruction_out),
        .ex_alu_result_out(ex_alu_result_out),
        .wb_writeback_data_out(wb_writeback_data_out),
        .wb_rd_out(wb_rd_out),
        .wb_regwrite_out(wb_regwrite_out),
        .stall_out(stall_out),
        .branch_taken_out(branch_taken_out),
        .forward_a_out(forward_a_out),
        .forward_b_out(forward_b_out)
    );

    always #5 clk = ~clk;

    // Record that each important pipeline mechanism actually occurred.
    always @(negedge clk) begin
        if (!reset) begin
            if (stall_out)
                saw_stall = 1'b1;
            if (branch_taken_out)
                saw_branch = 1'b1;
            if ((forward_a_out != 2'b00) ||
                (forward_b_out != 2'b00))
                saw_forwarding = 1'b1;
        end
    end

    task check_value;
        input [63:0] actual;
        input [63:0] expected;
        input [200*8:1] test_name;
        begin
            if (actual === expected) begin
                pass_count = pass_count + 1;
                $display("PASS: %0s | Value=%h", test_name, actual);
            end else begin
                fail_count = fail_count + 1;
                $display("FAIL: %0s | Expected=%h | Actual=%h",
                         test_name, expected, actual);
            end
        end
    endtask

    task check_flag;
        input actual;
        input expected;
        input [200*8:1] test_name;
        begin
            if (actual === expected) begin
                pass_count = pass_count + 1;
                $display("PASS: %0s", test_name);
            end else begin
                fail_count = fail_count + 1;
                $display("FAIL: %0s | Expected=%b | Actual=%b",
                         test_name, expected, actual);
            end
        end
    endtask

    initial begin
        $dumpfile("PipelinedCPU_tb.vcd");
        $dumpvars(0, PipelinedCPU_tb);

        clk = 1'b0;
        reset = 1'b1;
        pass_count = 0;
        fail_count = 0;
        cycle = 0;
        saw_stall = 1'b0;
        saw_branch = 1'b0;
        saw_forwarding = 1'b0;

        // x5 is a marker: the branch must skip the instruction that writes 99.
        dut.register_file.registers[5] = 64'd55;

        repeat (2) @(posedge clk);
        @(negedge clk);
        reset = 1'b0;

        $display("================================================");
        $display("       FIVE-STAGE PIPELINED CPU TEST");
        $display("================================================");

        // Allow the program to execute and the pipeline to drain.
        for (cycle = 0; cycle < 24; cycle = cycle + 1) begin
            @(posedge clk);
            #1;
            $display("Cycle %0d | PC=%h | IF/ID PC=%h | IF/ID instruction=%h | Stall=%b | Branch=%b | ForwardA=%b | ForwardB=%b",
                     cycle + 1, pc_out, if_id_pc_out,
                     if_id_instruction_out, stall_out,
                     branch_taken_out, forward_a_out, forward_b_out);
        end

        // Results of the arithmetic instructions.
        check_value(dut.register_file.registers[1], 64'd5,
                    "ADDI writes 5 to x1");
        check_value(dut.register_file.registers[2], 64'd3,
                    "ADDI writes 3 to x2");
        check_value(dut.register_file.registers[3], 64'd8,
                    "ADD writes 8 to x3");

        // The store uses forwarded rs2 data; the load returns the same word.
        check_value(dut.data_memory.memory[0], 64'd8,
                    "SD stores 8 in data memory");
        check_value(dut.register_file.registers[4], 64'd8,
                    "LD writes 8 to x4");

        // BEQ must flush the wrong-path instruction that writes x5 = 99.
        check_value(dut.register_file.registers[5], 64'd55,
                    "Taken BEQ flushes the wrong-path ADDI");

        check_value(dut.register_file.registers[6], 64'd12,
                    "Instruction after taken branch writes x6");
        check_value(dut.register_file.registers[7], 64'd7,
                    "Following instruction writes x7");

        // Verify that the test exercised the pipeline mechanisms.
        check_flag(saw_stall, 1'b1,
                   "Load-use hazard detection inserted a stall");
        check_flag(saw_branch, 1'b1,
                   "Taken branch was detected in EX");
        check_flag(saw_forwarding, 1'b1,
                   "Forwarding unit selected a bypass path");

        $display("------------------------------------------------");
        $display("PIPELINED CPU TEST SUMMARY");
        $display("Passed: %0d", pass_count);
        $display("Failed: %0d", fail_count);
        $display("------------------------------------------------");

        $finish;
    end

endmodule
