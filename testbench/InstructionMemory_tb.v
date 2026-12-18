`timescale 1ns/1ps

module InstructionMemory_tb;

    reg  [63:0] address;
    wire [31:0] instruction;

    integer pass_count;
    integer fail_count;

    localparam NOP = 32'h00000013;

    InstructionMemory #(
        .DEPTH(256),
        .PROGRAM_WORDS(22),
        .INIT_FILE("instructions.mem")
    ) uut (
        .address(address),
        .instruction(instruction)
    );

    task check_instruction;
        input [63:0] test_address;
        input [31:0] expected_instruction;
        input [160*8:1] test_name;
        begin
            address = test_address;
            #10;

            if (instruction === expected_instruction) begin
                pass_count = pass_count + 1;
                $display("PASS: %0s | Address=%h | Instruction=%h",
                         test_name, test_address, instruction);
            end else begin
                fail_count = fail_count + 1;
                $display("FAIL: %0s | Address=%h | Expected=%h | Actual=%h",
                         test_name, test_address, expected_instruction, instruction);
            end
        end
    endtask

    initial begin
        $dumpfile("InstructionMemory_tb.vcd");
        $dumpvars(0, InstructionMemory_tb);

        pass_count = 0;
        fail_count = 0;
        address = 64'd0;

        $display("================================================");
        $display("   INSTRUCTION MEMORY TEST - 22 WORD PROGRAM");
        $display("================================================");

        // Verify all 22 words in the current instructions.mem file.
        check_instruction(64'd0,  32'h00500093, "0: ADDI x1, x0, 5");
        check_instruction(64'd4,  32'h00300113, "1: ADDI x2, x0, 3");
        check_instruction(64'd8,  32'h002081b3, "2: ADD x3, x1, x2");
        check_instruction(64'd12, 32'h40208233, "3: SUB x4, x1, x2");
        check_instruction(64'd16, 32'h0020f2b3, "4: AND x5, x1, x2");
        check_instruction(64'd20, 32'h0020e333, "5: OR x6, x1, x2");
        check_instruction(64'd24, 32'h0020c3b3, "6: XOR x7, x1, x2");
        check_instruction(64'd28, 32'h00209433, "7: SLL x8, x1, x2");
        check_instruction(64'd32, 32'h0020d4b3, "8: SRL x9, x1, x2");
        check_instruction(64'd36, 32'h0030f513, "9: ANDI x10, x1, 3");
        check_instruction(64'd40, 32'h00816593, "10: ORI x11, x2, 8");
        check_instruction(64'd44, 32'h0030c613, "11: XORI x12, x1, 3");
        check_instruction(64'd48, 32'h00209693, "12: SLLI x13, x1, 2");
        check_instruction(64'd52, 32'h0010d713, "13: SRLI x14, x1, 1");
        check_instruction(64'd56, 32'h00303023, "14: SD x3, 0(x0)");
        check_instruction(64'd60, 32'h00003783, "15: LD x15, 0(x0)");
        check_instruction(64'd64, 32'h00108463, "16: BEQ x1, x1, +8");
        check_instruction(64'd68, 32'h06300893, "17: Wrong-path ADDI x17, x0, 99");
        check_instruction(64'd72, 32'h00114463, "18: BLT x2, x1, +8");
        check_instruction(64'd76, 32'h06300993, "19: Wrong-path ADDI x19, x0, 99");
        check_instruction(64'd80, 32'h00c00913, "20: ADDI x18, x0, 12");
        check_instruction(64'd84, NOP, "21: NOP");
        check_instruction(64'd88, NOP, "First unused program word returns NOP");

        // Word-alignment and address-range behavior.
        check_instruction(64'd1, NOP, "Unaligned address returns NOP");
        check_instruction(64'd2, NOP, "Unaligned address returns NOP");
        check_instruction(64'd1024, NOP, "Address beyond memory depth returns NOP");
        check_instruction(64'h0000000100000000, NOP,
                          "Address with nonzero upper bits returns NOP");

        $display("------------------------------------------------");
        $display("INSTRUCTION MEMORY SUMMARY");
        $display("Total: %0d | Passed: %0d | Failed: %0d",
                 pass_count + fail_count, pass_count, fail_count);
        $display("------------------------------------------------");

        $finish;
    end

endmodule
