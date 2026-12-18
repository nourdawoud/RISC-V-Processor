`timescale 1ns/1ps

module PC_BranchLogic_tb;

    reg clk;
    reg reset;
    reg [63:0] branch_immediate;
    reg Branch;
    reg [2:0] funct3;
    reg Zero;
    reg Less;
    reg LessUnsigned;
    wire [63:0] pc;
    wire [63:0] pc_plus4;
    wire [63:0] branch_target;
    wire [63:0] next_pc;
    wire PCSrc;
    integer errors;

    PC pc_register (
        .clk(clk),
        .reset(reset),
        .next_pc(next_pc),
        .pc(pc)
    );

    BranchLogic branch_logic (
        .pc(pc),
        .branch_immediate(branch_immediate),
        .Branch(Branch),
        .funct3(funct3),
        .Zero(Zero),
        .Less(Less),
        .LessUnsigned(LessUnsigned),
        .PCSrc(PCSrc),
        .pc_plus4(pc_plus4),
        .branch_target(branch_target),
        .next_pc(next_pc)
    );

    task check_branch;
        input [8*20-1:0] branch_name;
        input [2:0] test_funct3;
        input test_zero;
        input test_less;
        input test_less_unsigned;
        input expected_pcsrc;
        input [63:0] expected_next_pc;

        begin
            Branch = 1'b1;
            funct3 = test_funct3;
            Zero = test_zero;
            Less = test_less;
            LessUnsigned = test_less_unsigned;
            #1;

            if (PCSrc === expected_pcsrc && next_pc === expected_next_pc)
                $display("PASS: %s", branch_name);
            else begin
                $display("FAIL: %s, PCSrc=%b next_pc=%h", branch_name, PCSrc, next_pc);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("PC_BranchLogic_tb.vcd");
        $dumpvars(0, PC_BranchLogic_tb);
    end

    initial begin
        clk = 1'b0;
        reset = 1'b1;
        branch_immediate = 64'd16;
        Branch = 1'b0;
        funct3 = 3'b000;
        Zero = 1'b0;
        Less = 1'b0;
        LessUnsigned = 1'b0;
        errors = 0;

        #5;
        clk = 1'b1;
        #1;
        if (pc === 64'd0)
            $display("PASS: PC reset");
        else begin
            $display("FAIL: PC reset, got %h", pc);
            errors = errors + 1;
        end

        clk = 1'b0;
        reset = 1'b0;
        #1;
        if (pc_plus4 === 64'd4 && next_pc === 64'd4)
            $display("PASS: PC + 4 selection");
        else begin
            $display("FAIL: PC + 4 selection, pc_plus4=%h next_pc=%h", pc_plus4, next_pc);
            errors = errors + 1;
        end

        #5;
        clk = 1'b1;
        #1;
        if (pc === 64'd4)
            $display("PASS: PC sequential update");
        else begin
            $display("FAIL: PC sequential update, got %h", pc);
            errors = errors + 1;
        end
        clk = 1'b0;

        check_branch("BEQ taken", 3'b000, 1'b1, 1'b0, 1'b0, 1'b1, 64'd20);
        check_branch("BEQ not taken", 3'b000, 1'b0, 1'b0, 1'b0, 1'b0, 64'd8);
        check_branch("BNE taken", 3'b001, 1'b0, 1'b0, 1'b0, 1'b1, 64'd20);
        check_branch("BNE not taken", 3'b001, 1'b1, 1'b0, 1'b0, 1'b0, 64'd8);
        check_branch("BLT taken", 3'b100, 1'b0, 1'b1, 1'b0, 1'b1, 64'd20);
        check_branch("BLT not taken", 3'b100, 1'b0, 1'b0, 1'b0, 1'b0, 64'd8);
        check_branch("BGE taken", 3'b101, 1'b0, 1'b0, 1'b0, 1'b1, 64'd20);
        check_branch("BGE not taken", 3'b101, 1'b0, 1'b1, 1'b0, 1'b0, 64'd8);
        check_branch("BLTU taken", 3'b110, 1'b0, 1'b0, 1'b1, 1'b1, 64'd20);
        check_branch("BLTU not taken", 3'b110, 1'b0, 1'b0, 1'b0, 1'b0, 64'd8);
        check_branch("BGEU taken", 3'b111, 1'b0, 1'b0, 1'b0, 1'b1, 64'd20);
        check_branch("BGEU not taken", 3'b111, 1'b0, 1'b0, 1'b1, 1'b0, 64'd8);

        Branch = 1'b1;
        funct3 = 3'b000;
        Zero = 1'b1;
        branch_immediate = 64'd16;
        #1;
        if (PCSrc === 1'b1 && next_pc === 64'd20)
            $display("PASS: Branch target selected for PC update");
        else begin
            $display("FAIL: Branch target selection, PCSrc=%b next_pc=%h", PCSrc, next_pc);
            errors = errors + 1;
        end

        #5;
        clk = 1'b1;
        #1;
        if (pc === 64'd20)
            $display("PASS: PC updates to branch target");
        else begin
            $display("FAIL: PC branch update, got %h", pc);
            errors = errors + 1;
        end
        clk = 1'b0;

        funct3 = 3'b100;
        Less = 1'b1;
        branch_immediate = -64'sd8;
        #1;
        if (PCSrc === 1'b1 && branch_target === 64'd12 && next_pc === 64'd12)
            $display("PASS: Backward branch target calculation");
        else begin
            $display("FAIL: Backward branch target, target=%h next_pc=%h", branch_target, next_pc);
            errors = errors + 1;
        end

        #5;
        clk = 1'b1;
        #1;
        if (pc === 64'd12)
            $display("PASS: PC updates to backward branch target");
        else begin
            $display("FAIL: Backward branch PC update, got %h", pc);
            errors = errors + 1;
        end
        clk = 1'b0;

        Branch = 1'b0;
        #1;
        if (PCSrc === 1'b0 && next_pc === 64'd16)
            $display("PASS: Branch disabled selects PC + 4");
        else begin
            $display("FAIL: Branch disabled, PCSrc=%b next_pc=%h", PCSrc, next_pc);
            errors = errors + 1;
        end

        Branch = 1'b1;
        funct3 = 3'b010;
        #1;
        if (PCSrc === 1'b0 && next_pc === 64'd16)
            $display("PASS: Unsupported funct3 selects PC + 4");
        else begin
            $display("FAIL: Unsupported funct3, PCSrc=%b next_pc=%h", PCSrc, next_pc);
            errors = errors + 1;
        end

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED: %0d error(s)", errors);

        #10;
        $finish;
    end

endmodule
