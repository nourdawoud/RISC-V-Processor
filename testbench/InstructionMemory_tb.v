`timescale 1ns/1ps

module InstructionMemory_tb;

    reg  [63:0] address;
    wire [31:0] instruction;

    integer pass_count;
    integer fail_count;

    localparam NOP = 32'h00000013;

    InstructionMemory #(
        .DEPTH(256),
        .PROGRAM_WORDS(9),
        .INIT_FILE("instructions.mem")
    ) uut (
        .address(address),
        .instruction(instruction)
    );

    task check_instruction;
        input [63:0] test_address;
        input [31:0] expected_instruction;
        begin
            address = test_address;
            #10;

            if (instruction === expected_instruction) begin
                pass_count = pass_count + 1;
                $display("PASS | Address=%h | Instruction=%h",
                         test_address, instruction);
            end else begin
                fail_count = fail_count + 1;
                $display("FAIL | Address=%h | Expected=%h | Actual=%h",
                         test_address, expected_instruction, instruction);
            end
        end
    endtask

    initial begin
        pass_count = 0;
        fail_count = 0;
        address = 64'd0;

        $display("======================================");
        $display("  INSTRUCTION MEMORY TEST");
        $display("======================================");

        // Check all nine preloaded instructions.
        check_instruction(64'd0,  32'h00500093);
        check_instruction(64'd4,  32'h00300113);
        check_instruction(64'd8,  32'h002081b3);
        check_instruction(64'd12, 32'h00303023);
        check_instruction(64'd16, 32'h00003203);
        check_instruction(64'd20, 32'h00418463);
        check_instruction(64'd24, 32'h06300293);
        check_instruction(64'd28, 32'h00c00313);
        check_instruction(64'd32, 32'h00700393);

        // Check unaligned addresses.
        check_instruction(64'd1, NOP);
        check_instruction(64'd2, NOP);

        // Check an address outside memory depth.
        check_instruction(64'd1024, NOP);

        // Check an address with nonzero upper 32 bits.
        check_instruction(64'h0000000100000000, NOP);

        $display("======================================");
        $display("TOTAL PASSED: %0d", pass_count);
        $display("TOTAL FAILED: %0d", fail_count);
        $display("======================================");

        $finish;
    end

endmodule
