`timescale 1ns/1ps

module ImmediateGenerator_tb;

    reg  [31:0] instruction;
    reg  [1:0]  imm_type;
    wire [63:0] immediate;

    ImmediateGenerator uut (
        .instruction(instruction),
        .imm_type(imm_type),
        .immediate(immediate)
    );

    initial begin
        $dumpfile("ImmediateGenerator_tb.vcd");
        $dumpvars(0, ImmediateGenerator_tb);
    end

    initial begin
        instruction = 32'd0;
        imm_type = 2'b00;

        $display("========================================");
        $display("Immediate Generator Testbench Started");
        $display("========================================");

        // Test 1: I-Type positive, imm = 10
        instruction = 32'd0;
        instruction[31:20] = 12'd10;
        imm_type = 2'b00;
        #10;
        if (immediate === 64'd10)
            $display("PASS: I-Type positive immediate");
        else
            $display("FAIL: I-Type positive - got %h", immediate);

        // Test 2: I-Type negative, imm = -10
        instruction = 32'd0;
        instruction[31:20] = 12'hFF6;
        imm_type = 2'b00;
        #10;
        if (immediate === 64'hFFFF_FFFF_FFFF_FFF6)
            $display("PASS: I-Type negative / sign extension");
        else
            $display("FAIL: I-Type negative - got %h", immediate);

        // Test 3: S-Type positive, imm = 16
        instruction = 32'd0;
        instruction[31:25] = 7'd0;
        instruction[11:7]  = 5'd16;
        imm_type = 2'b01;
        #10;
        if (immediate === 64'd16)
            $display("PASS: S-Type positive immediate");
        else
            $display("FAIL: S-Type positive - got %h", immediate);

        // Test 4: S-Type negative, imm = -8
        instruction = 32'd0;
        instruction[31:25] = 7'b1111111;
        instruction[11:7]  = 5'b11000;
        imm_type = 2'b01;
        #10;
        if (immediate === 64'hFFFF_FFFF_FFFF_FFF8)
            $display("PASS: S-Type negative / sign extension");
        else
            $display("FAIL: S-Type negative - got %h", immediate);

        // Test 5: B-Type positive, imm = 16
        instruction = 32'd0;
        instruction[31]    = 1'b0;
        instruction[7]     = 1'b0;
        instruction[30:25] = 6'b000000;
        instruction[11:8]  = 4'b1000;
        imm_type = 2'b10;
        #10;
        if (immediate === 64'd16)
            $display("PASS: B-Type positive immediate");
        else
            $display("FAIL: B-Type positive - got %h", immediate);

        // Test 6: B-Type negative, imm = -4
        instruction = 32'd0;
        instruction[31]    = 1'b1;
        instruction[7]     = 1'b1;
        instruction[30:25] = 6'b111111;
        instruction[11:8]  = 4'b1110;
        imm_type = 2'b10;
        #10;
        if (immediate === 64'hFFFF_FFFF_FFFF_FFFC)
            $display("PASS: B-Type negative / sign extension");
        else
            $display("FAIL: B-Type negative - got %h", immediate);

        // Test 7: Shift-Type, shamt = 3
        instruction = 32'd0;
        instruction[25:20] = 6'd3;
        imm_type = 2'b11;
        #10;
        if (immediate === 64'd3)
            $display("PASS: Shift immediate");
        else
            $display("FAIL: Shift immediate - got %h", immediate);

        // Test 8: Shift-Type, shamt = 63
        instruction = 32'd0;
        instruction[25:20] = 6'd63;
        imm_type = 2'b11;
        #10;
        if (immediate === 64'd63)
            $display("PASS: Maximum RV64 shift amount");
        else
            $display("FAIL: Maximum RV64 shamt - got %h", immediate);

        $display("========================================");
        $display("Immediate Generator Testbench Finished");
        $display("========================================");

        $finish;
    end

endmodule
