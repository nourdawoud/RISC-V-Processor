`timescale 1ns/1ps

module PC_BranchLogic_tb;

    reg clk;
    reg reset;
    reg [63:0] branch_immediate;
    reg Branch;
    reg [2:0] funct3;
    reg Zero;
    reg Less;
    wire [63:0] pc;
    wire [63:0] pc_plus4;
    wire [63:0] branch_target;
    wire [63:0] next_pc;
    wire PCSrc;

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
        .PCSrc(PCSrc),
        .pc_plus4(pc_plus4),
        .branch_target(branch_target),
        .next_pc(next_pc)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("PC_BranchLogic_tb.vcd");
        $dumpvars(0, PC_BranchLogic_tb);
    end

    initial begin
        clk = 1'b0;
        reset = 1'b1;
        branch_immediate = 64'd0;
        Branch = 1'b0;
        funct3 = 3'b000;
        Zero = 1'b0;
        Less = 1'b0;

        @(posedge clk);
        #1;
        if (pc === 64'd0)
            $display("PASS: PC reset");
        else
            $display("FAIL: PC reset, got %h", pc);

        reset = 1'b0;
        #1;
        if (pc_plus4 === 64'd4 && next_pc === 64'd4)
            $display("PASS: PC + 4 selection");
        else
            $display("FAIL: PC + 4 selection, pc_plus4=%h next_pc=%h", pc_plus4, next_pc);

        @(posedge clk);
        #1;
        if (pc === 64'd4)
            $display("PASS: PC sequential update");
        else
            $display("FAIL: PC sequential update, got %h", pc);

        Branch = 1'b1;
        funct3 = 3'b000;
        Zero = 1'b1;
        branch_immediate = 64'd16;
        #1;
        if (PCSrc === 1'b1 && branch_target === 64'd20 && next_pc === 64'd20)
            $display("PASS: BEQ taken");
        else
            $display("FAIL: BEQ taken, PCSrc=%b target=%h next_pc=%h", PCSrc, branch_target, next_pc);

        @(posedge clk);
        #1;
        if (pc === 64'd20)
            $display("PASS: PC updates to BEQ target");
        else
            $display("FAIL: BEQ target PC update, got %h", pc);

        Zero = 1'b0;
        branch_immediate = 64'd8;
        #1;
        if (PCSrc === 1'b0 && next_pc === 64'd24)
            $display("PASS: BEQ not taken");
        else
            $display("FAIL: BEQ not taken, PCSrc=%b next_pc=%h", PCSrc, next_pc);

        @(posedge clk);
        #1;
        if (pc === 64'd24)
            $display("PASS: PC + 4 after BEQ not taken");
        else
            $display("FAIL: PC update after BEQ not taken, got %h", pc);

        funct3 = 3'b100;
        Less = 1'b1;
        Zero = 1'b0;
        branch_immediate = -64'sd8;
        #1;
        if (PCSrc === 1'b1 && branch_target === 64'd16 && next_pc === 64'd16)
            $display("PASS: BLT taken with backward offset");
        else
            $display("FAIL: BLT taken, PCSrc=%b target=%h next_pc=%h", PCSrc, branch_target, next_pc);

        @(posedge clk);
        #1;
        if (pc === 64'd16)
            $display("PASS: PC updates to BLT target");
        else
            $display("FAIL: BLT target PC update, got %h", pc);

        Less = 1'b0;
        branch_immediate = 64'd8;
        #1;
        if (PCSrc === 1'b0 && next_pc === 64'd20)
            $display("PASS: BLT not taken");
        else
            $display("FAIL: BLT not taken, PCSrc=%b next_pc=%h", PCSrc, next_pc);

        Branch = 1'b0;
        Zero = 1'b1;
        Less = 1'b1;
        #1;
        if (PCSrc === 1'b0 && next_pc === 64'd20)
            $display("PASS: No branch when Branch is low");
        else
            $display("FAIL: Branch disabled, PCSrc=%b next_pc=%h", PCSrc, next_pc);

        #10;
        $finish;
    end

endmodule
