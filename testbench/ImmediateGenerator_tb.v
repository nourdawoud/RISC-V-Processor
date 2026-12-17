
`timescale 1ns/1ps

module ImmediateGenerator_tb;

    reg  [31:0] instruction;
    reg  [1:0]  imm_type;
    wire [63:0] immediate;

    integer pass_count;
    integer fail_count;

    ImmediateGenerator uut (
        .instruction(instruction),
        .imm_type(imm_type),
        .immediate(immediate)
    );

    initial begin
        $dumpfile("ImmediateGenerator_tb.vcd");
        $dumpvars(0, ImmediateGenerator_tb);
    end

    // Task to check the expected immediate value
    task check_result;
        input [63:0] expected;
        input [200*8:1] test_name;
        begin
            if (immediate === expected) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s | Expected: %h | Got: %h",
                         test_name, expected, immediate);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        pass_count = 0;
        fail_count = 0;

        instruction = 32'd0;
        imm_type = 2'b00;

        $display("========================================");
        $display(" Immediate Generator Testbench Started");
        $display("========================================");

        // ========================================
        // I-TYPE TESTS
        // ========================================

        // Test 1: I-Type positive, imm = 10
        instruction = 32'd0;
        instruction[31:20] = 12'd10;
        imm_type = 2'b00;
        #10;
        check_result(64'd10, "I-Type positive immediate");

        // Test 2: I-Type negative, imm = -10
        instruction = 32'd0;
        instruction[31:20] = 12'hFF6;
        imm_type = 2'b00;
        #10;
        check_result(64'hFFFF_FFFF_FFFF_FFF6,
                     "I-Type negative / sign extension");

        // Test 3: Maximum positive I-Type, imm = 2047
        instruction = 32'd0;
        instruction[31:20] = 12'h7FF;
        imm_type = 2'b00;
        #10;
        check_result(64'd2047, "I-Type maximum positive");

        // Test 4: Minimum negative I-Type, imm = -2048
        instruction = 32'd0;
        instruction[31:20] = 12'h800;
        imm_type = 2'b00;
        #10;
        check_result(64'hFFFF_FFFF_FFFF_F800,
                     "I-Type minimum negative");

        // ========================================
        // S-TYPE TESTS
        // ========================================

        // Test 5: S-Type positive, imm = 16
        instruction = 32'd0;
        instruction[31:25] = 7'd0;
        instruction[11:7]  = 5'd16;
        imm_type = 2'b01;
        #10;
        check_result(64'd16, "S-Type positive immediate");

        // Test 6: S-Type negative, imm = -8
        instruction = 32'd0;
        instruction[31:25] = 7'b1111111;
        instruction[11:7]  = 5'b11000;
        imm_type = 2'b01;
        #10;
        check_result(64'hFFFF_FFFF_FFFF_FFF8,
                     "S-Type negative / sign extension");

        // Test 7: Maximum positive S-Type, imm = 2047
        instruction = 32'd0;
        instruction[31:25] = 7'b0111111;
        instruction[11:7]  = 5'b11111;
        imm_type = 2'b01;
        #10;
        check_result(64'd2047, "S-Type maximum positive");

        // Test 8: Minimum negative S-Type, imm = -2048
        instruction = 32'd0;
        instruction[31:25] = 7'b1000000;
        instruction[11:7]  = 5'b00000;
        imm_type = 2'b01;
        #10;
        check_result(64'hFFFF_FFFF_FFFF_F800,
                     "S-Type minimum negative");

        // ========================================
        // B-TYPE TESTS
        // ========================================

        // Test 9: B-Type positive, imm = 16
        instruction = 32'd0;
        instruction[31]    = 1'b0;
        instruction[7]     = 1'b0;
        instruction[30:25] = 6'b000000;
        instruction[11:8]  = 4'b1000;
        imm_type = 2'b10;
        #10;
        check_result(64'd16, "B-Type positive immediate");

        // Test 10: B-Type negative, imm = -4
        instruction = 32'd0;
        instruction[31]    = 1'b1;
        instruction[7]     = 1'b1;
        instruction[30:25] = 6'b111111;
        instruction[11:8]  = 4'b1110;
        imm_type = 2'b10;
        #10;
        check_result(64'hFFFF_FFFF_FFFF_FFFC,
                     "B-Type negative / sign extension");

        // Test 11: B-Type maximum positive, imm = 4094
        instruction = 32'd0;
        instruction[31]    = 1'b0;
        instruction[7]     = 1'b1;  // Corrected bit 11
        instruction[30:25] = 6'b111111;
        instruction[11:8]  = 4'b1111;
        imm_type = 2'b10;
        #10;
        check_result(64'd4094, "B-Type maximum positive");

        // Test 12: B-Type minimum negative, imm = -4096
        instruction = 32'd0;
        instruction[31]    = 1'b1;
        instruction[7]     = 1'b0;
        instruction[30:25] = 6'b000000;
        instruction[11:8]  = 4'b0000;
        imm_type = 2'b10;
        #10;
        check_result(64'hFFFF_FFFF_FFFF_F000,
                     "B-Type minimum negative");

        // ========================================
        // SHIFT-TYPE TESTS
        // ========================================

        // Test 13: Shift amount = 3
        instruction = 32'd0;
        instruction[25:20] = 6'd3;
        imm_type = 2'b11;
        #10;
        check_result(64'd3, "Shift immediate = 3");

        // Test 14: Maximum RV64 shift amount = 63
        instruction = 32'd0;
        instruction[25:20] = 6'd63;
        imm_type = 2'b11;
        #10;
        check_result(64'd63, "Maximum RV64 shift amount");

        // Test 15: Minimum shift amount = 0
        instruction = 32'd0;
        instruction[25:20] = 6'd0;
        imm_type = 2'b11;
        #10;
        check_result(64'd0, "Minimum shift amount");

        // Test 16: Shift amount must be zero-extended
        instruction = 32'd0;
        instruction[31] = 1'b1;
        instruction[25:20] = 6'd32;
        imm_type = 2'b11;
        #10;
        check_result(64'd32, "Shift zero extension");

        // ========================================
        // DEFAULT CASE TEST
        // ========================================

        // Test 17: Unknown imm_type (X)
        instruction = 32'd0;
        imm_type = 2'bxx;
        #10;
        check_result(64'd0, "Default case for unknown imm_type");

        // ========================================
        // COMBINATIONAL BEHAVIOR TEST
        // ========================================

        // Test 18: Output changes without clock
        instruction = 32'd0;
        instruction[31:20] = 12'd10;
        imm_type = 2'b00;
        #10;

        if (immediate === 64'd10) begin
            instruction[31:20] = 12'd25;
            #1;

            check_result(64'd25,
                         "Combinational update without clock");
        end
        else begin
            $display("FAIL: Combinational behavior initial setup");
            fail_count = fail_count + 1;
        end

        // Test 19: Output changes when imm_type changes
        instruction = 32'd0;
        instruction[31:20] = 12'd10;
        imm_type = 2'b00;
        #10;

        imm_type = 2'b11;
        instruction[25:20] = 6'd5;
        #1;

        check_result(64'd5,
                     "Output updates when imm_type changes");

        // ========================================
        // FINAL SUMMARY
        // ========================================

        $display("========================================");
        $display(" Immediate Generator Test Results");
        $display("========================================");
        $display("Total Tests : %0d", pass_count + fail_count);
        $display("Passed      : %0d", pass_count);
        $display("Failed      : %0d", fail_count);
        $display("========================================");

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;

    end

endmodule
