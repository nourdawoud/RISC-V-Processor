`timescale 1ns/1ps

module PipelinedCPU #(
    parameter IMEM_DEPTH = 256,
    parameter PROGRAM_WORDS = 9,
    parameter IMEM_FILE = "instructions.mem"
)(
    input  wire        clk,
    input  wire        reset,

    // Fetch / decode visibility.
    output wire [63:0] pc_out,
    output wire [63:0] if_id_pc_out,
    output wire [31:0] if_id_instruction_out,

    // Execute / memory / write-back visibility.
    output wire [63:0] ex_alu_result_out,
    output wire [63:0] wb_writeback_data_out,
    output wire [4:0]  wb_rd_out,
    output wire        wb_regwrite_out,

    // Hazard and forwarding visibility.
    output wire        stall_out,
    output wire        branch_taken_out,
    output wire [1:0]  forward_a_out,
    output wire [1:0]  forward_b_out
);

    localparam NOP = 32'h00000013;

    // ----------------------------------------------------------------
    // IF stage: PC and instruction fetch.
    // ----------------------------------------------------------------
    reg [63:0] pc_current;
    wire [31:0] fetched_instruction;
    wire [63:0] next_pc;

    wire [63:0] if_id_pc;
    wire [31:0] if_id_instruction;
    wire if_id_enable;
    wire if_id_flush;

    InstructionMemory #(
        .DEPTH(IMEM_DEPTH),
        .PROGRAM_WORDS(PROGRAM_WORDS),
        .INIT_FILE(IMEM_FILE)
    ) instruction_memory (
        .address(pc_current),
        .instruction(fetched_instruction)
    );

    // The branch is resolved in EX. A taken branch redirects the PC
    // and flushes the two younger instructions in IF/ID and ID/EX.
    assign if_id_enable = !stall_out;
    assign if_id_flush  = branch_taken_out;

    always @(posedge clk) begin
        if (reset)
            pc_current <= 64'd0;
        else if (branch_taken_out)
            pc_current <= branch_target_ex;
        else if (!stall_out)
            pc_current <= pc_current + 64'd4;
    end

    IF_ID_Register if_id_register (
        .clk(clk),
        .reset(reset),
        .enable(if_id_enable),
        .flush(if_id_flush),
        .pc_in(pc_current),
        .instruction_in(fetched_instruction),
        .pc_out(if_id_pc),
        .instruction_out(if_id_instruction)
    );

    // ----------------------------------------------------------------
    // ID stage: decode, register read, and immediate generation.
    // ----------------------------------------------------------------
    wire [6:0] id_opcode;
    wire [4:0] id_rd;
    wire [2:0] id_funct3;
    wire [4:0] id_rs1;
    wire [4:0] id_rs2;
    wire [6:0] id_funct7;

    assign id_opcode = if_id_instruction[6:0];
    assign id_rd     = if_id_instruction[11:7];
    assign id_funct3 = if_id_instruction[14:12];
    assign id_rs1    = if_id_instruction[19:15];
    assign id_rs2    = if_id_instruction[24:20];
    assign id_funct7 = if_id_instruction[31:25];

    wire id_RegWrite;
    wire id_MemWrite;
    wire id_MemRead;
    wire id_ALUSrc;
    wire id_MemToReg;
    wire id_Branch;
    wire [3:0] id_ALUControl;
    wire [1:0] id_imm_type;

    ControlUnit control_unit (
        .opcode(id_opcode),
        .funct3(id_funct3),
        .funct7(id_funct7),
        .RegWrite(id_RegWrite),
        .MemWrite(id_MemWrite),
        .MemRead(id_MemRead),
        .ALUSrc(id_ALUSrc),
        .MemToReg(id_MemToReg),
        .Branch(id_Branch),
        .ALUControl(id_ALUControl),
        .imm_type(id_imm_type)
    );

    wire [63:0] regfile_read1;
    wire [63:0] regfile_read2;
    wire [63:0] id_rs1_value;
    wire [63:0] id_rs2_value;
    wire [63:0] id_immediate;

    // MEM/WB signals are declared here for the ID-stage write-through
    // bypass and are driven by the MEM/WB register below.
    wire [63:0] mem_wb_alu_result;
    wire [63:0] mem_wb_memory_read_data;
    wire [4:0]  mem_wb_rd;
    wire        mem_wb_RegWrite;
    wire        mem_wb_MemToReg;
    wire [63:0] mem_wb_writeback_data;

    RegisterFile register_file (
        .clk(clk),
        .RegWrite(mem_wb_RegWrite && !reset),
        .rs1(id_rs1),
        .rs2(id_rs2),
        .rd(mem_wb_rd),
        .write_data(mem_wb_writeback_data),
        .read_data1(regfile_read1),
        .read_data2(regfile_read2)
    );

    // If WB writes a register while ID reads it, forward that value
    // before the ID/EX register captures its operands.
    assign id_rs1_value =
        (mem_wb_RegWrite && (mem_wb_rd != 5'd0) &&
         (mem_wb_rd == id_rs1))
        ? mem_wb_writeback_data : regfile_read1;

    assign id_rs2_value =
        (mem_wb_RegWrite && (mem_wb_rd != 5'd0) &&
         (mem_wb_rd == id_rs2))
        ? mem_wb_writeback_data : regfile_read2;

    ImmediateGenerator immediate_generator (
        .instruction(if_id_instruction),
        .imm_type(id_imm_type),
        .immediate(id_immediate)
    );

    // Identify which source fields the current instruction actually uses.
    reg if_id_uses_rs1;
    reg if_id_uses_rs2;

    always @(*) begin
        if_id_uses_rs1 = 1'b0;
        if_id_uses_rs2 = 1'b0;

        case (id_opcode)
            7'b0110011: begin // R-type
                if_id_uses_rs1 = 1'b1;
                if_id_uses_rs2 = 1'b1;
            end
            7'b0010011: begin // I-type arithmetic / shifts
                if_id_uses_rs1 = 1'b1;
            end
            7'b0000011: begin // LD
                if_id_uses_rs1 = 1'b1;
            end
            7'b0100011: begin // SD
                if_id_uses_rs1 = 1'b1;
                if_id_uses_rs2 = 1'b1;
            end
            7'b1100011: begin // Conditional branches
                if_id_uses_rs1 = 1'b1;
                if_id_uses_rs2 = 1'b1;
            end
            default: begin
                if_id_uses_rs1 = 1'b0;
                if_id_uses_rs2 = 1'b0;
            end
        endcase
    end

    // ----------------------------------------------------------------
    // Load-use hazard detection: inserts one bubble and holds fetch.
    // ----------------------------------------------------------------
    wire id_ex_MemRead;
    wire [4:0] id_ex_rd;
    wire stall;

    HazardDetectionUnit hazard_detection_unit (
        .id_ex_memread(id_ex_MemRead),
        .id_ex_rd(id_ex_rd),
        .if_id_uses_rs1(if_id_uses_rs1),
        .if_id_uses_rs2(if_id_uses_rs2),
        .if_id_rs1(id_rs1),
        .if_id_rs2(id_rs2),
        .stall(stall)
    );

    assign stall_out = stall;

    // ----------------------------------------------------------------
    // ID/EX pipeline register.
    // On a load-use stall or taken branch, clear controls to inject
    // a bubble into the EX stage.
    // ----------------------------------------------------------------
    wire [63:0] id_ex_pc;
    wire [63:0] id_ex_rs1_value;
    wire [63:0] id_ex_rs2_value;
    wire [63:0] id_ex_immediate;
    wire [4:0]  id_ex_rs1;
    wire [4:0]  id_ex_rs2;
    wire [2:0]  id_ex_funct3;
    wire [3:0]  id_ex_ALUControl;
    wire        id_ex_RegWrite;
    wire        id_ex_MemWrite;
    wire        id_ex_MemToReg;
    wire        id_ex_ALUSrc;
    wire        id_ex_Branch;

    ID_EX_Register id_ex_register (
        .clk(clk),
        .reset(reset),
        .flush(stall || branch_taken_out),

        .pc_in(if_id_pc),
        .rs1_value_in(id_rs1_value),
        .rs2_value_in(id_rs2_value),
        .immediate_in(id_immediate),

        .rs1_in(id_rs1),
        .rs2_in(id_rs2),
        .rd_in(id_rd),
        .funct3_in(id_funct3),
        .ALUControl_in(id_ALUControl),

        .RegWrite_in(id_RegWrite),
        .MemRead_in(id_MemRead),
        .MemWrite_in(id_MemWrite),
        .MemToReg_in(id_MemToReg),
        .ALUSrc_in(id_ALUSrc),
        .Branch_in(id_Branch),

        .pc_out(id_ex_pc),
        .rs1_value_out(id_ex_rs1_value),
        .rs2_value_out(id_ex_rs2_value),
        .immediate_out(id_ex_immediate),

        .rs1_out(id_ex_rs1),
        .rs2_out(id_ex_rs2),
        .rd_out(id_ex_rd),
        .funct3_out(id_ex_funct3),
        .ALUControl_out(id_ex_ALUControl),

        .RegWrite_out(id_ex_RegWrite),
        .MemRead_out(id_ex_MemRead),
        .MemWrite_out(id_ex_MemWrite),
        .MemToReg_out(id_ex_MemToReg),
        .ALUSrc_out(id_ex_ALUSrc),
        .Branch_out(id_ex_Branch)
    );

    // ----------------------------------------------------------------
    // EX stage: operand forwarding, ALU execution, and branch decision.
    // ----------------------------------------------------------------
    wire ex_mem_RegWrite;
    wire ex_mem_MemRead;
    wire [4:0] ex_mem_rd;
    wire [63:0] ex_mem_alu_result;
    wire [63:0] ex_mem_store_data;

    wire [1:0] forward_a;
    wire [1:0] forward_b;

    ForwardingUnit forwarding_unit (
        .ex_rs1(id_ex_rs1),
        .ex_rs2(id_ex_rs2),

        .ex_mem_regwrite(ex_mem_RegWrite),
        .ex_mem_memread(ex_mem_MemRead),
        .ex_mem_rd(ex_mem_rd),

        .mem_wb_regwrite(mem_wb_RegWrite),
        .mem_wb_rd(mem_wb_rd),

        .forward_a(forward_a),
        .forward_b(forward_b)
    );

    wire [63:0] forwarded_rs1;
    wire [63:0] forwarded_rs2;
    wire [63:0] alu_operand_b_ex;

    assign forwarded_rs1 =
        (forward_a == 2'b10) ? ex_mem_alu_result :
        (forward_a == 2'b01) ? mem_wb_writeback_data :
                               id_ex_rs1_value;

    assign forwarded_rs2 =
        (forward_b == 2'b10) ? ex_mem_alu_result :
        (forward_b == 2'b01) ? mem_wb_writeback_data :
                               id_ex_rs2_value;

    assign alu_operand_b_ex =
        id_ex_ALUSrc ? id_ex_immediate : forwarded_rs2;

    wire [63:0] alu_result_ex;
    wire Zero_ex;
    wire Less_ex;
    wire LessUnsigned_ex;

    ALU alu (
        .A(forwarded_rs1),
        .B(alu_operand_b_ex),
        .ALUControl(id_ex_ALUControl),
        .Result(alu_result_ex),
        .BranchLogicZero(Zero_ex),
        .Less(Less_ex),
        .LessUnsigned(LessUnsigned_ex)
    );

    wire [63:0] pc_plus4_ex;
    wire [63:0] branch_target_ex;
    wire [63:0] next_pc_ex;
    wire branch_taken;

    BranchLogic branch_logic (
        .pc(id_ex_pc),
        .branch_immediate(id_ex_immediate),
        .Branch(id_ex_Branch),
        .funct3(id_ex_funct3),
        .Zero(Zero_ex),
        .Less(Less_ex),
        .LessUnsigned(LessUnsigned_ex),
        .PCSrc(branch_taken),
        .pc_plus4(pc_plus4_ex),
        .branch_target(branch_target_ex),
        .next_pc(next_pc_ex)
    );

    assign branch_taken_out = branch_taken;
    assign forward_a_out = forward_a;
    assign forward_b_out = forward_b;

    // ----------------------------------------------------------------
    // EX/MEM pipeline register.
    // Store data is the forwarded rs2 value, not the ALU immediate.
    // ----------------------------------------------------------------
    wire [63:0] ex_mem_pc;
    wire [63:0] ex_mem_alu_result;
    wire [63:0] ex_mem_pc_unused;
    wire [4:0]  ex_mem_rd_unused;
    wire        ex_mem_MemWrite;
    wire        ex_mem_MemToReg;

    EX_MEM_Register ex_mem_register (
        .clk(clk),
        .reset(reset),

        .pc_in(id_ex_pc),
        .alu_result_in(alu_result_ex),
        .store_data_in(forwarded_rs2),
        .rd_in(id_ex_rd),

        .RegWrite_in(id_ex_RegWrite),
        .MemRead_in(id_ex_MemRead),
        .MemWrite_in(id_ex_MemWrite),
        .MemToReg_in(id_ex_MemToReg),

        .pc_out(ex_mem_pc),
        .alu_result_out(ex_mem_alu_result),
        .store_data_out(ex_mem_store_data),
        .rd_out(ex_mem_rd_unused),

        .RegWrite_out(ex_mem_RegWrite),
        .MemRead_out(ex_mem_MemRead),
        .MemWrite_out(ex_mem_MemWrite),
        .MemToReg_out(ex_mem_MemToReg)
    );

    // Use a single, consistently named EX/MEM destination and ALU result.
    assign ex_mem_rd = ex_mem_rd_unused;
    assign ex_mem_alu_result = ex_mem_alu_result;

    // ----------------------------------------------------------------
    // MEM stage: 64-bit load/store access.
    // ----------------------------------------------------------------
    wire [63:0] memory_read_data;

    DataMemory data_memory (
        .clk(clk),
        .MemRead(ex_mem_MemRead && !reset),
        .MemWrite(ex_mem_MemWrite && !reset),
        .address(ex_mem_alu_result),
        .write_data(ex_mem_store_data),
        .read_data(memory_read_data)
    );

    // ----------------------------------------------------------------
    // MEM/WB pipeline register and WB stage.
    // ----------------------------------------------------------------
    MEM_WB_Register mem_wb_register (
        .clk(clk),
        .reset(reset),

        .alu_result_in(ex_mem_alu_result),
        .memory_read_data_in(memory_read_data),
        .rd_in(ex_mem_rd),

        .RegWrite_in(ex_mem_RegWrite),
        .MemToReg_in(ex_mem_MemToReg),

        .alu_result_out(mem_wb_alu_result),
        .memory_read_data_out(mem_wb_memory_read_data),
        .rd_out(mem_wb_rd),

        .RegWrite_out(mem_wb_RegWrite),
        .MemToReg_out(mem_wb_MemToReg)
    );

    assign mem_wb_writeback_data =
        mem_wb_MemToReg ? mem_wb_memory_read_data : mem_wb_alu_result;

    // ----------------------------------------------------------------
    // Debug outputs.
    // ----------------------------------------------------------------
    assign pc_out                  = pc_current;
    assign if_id_pc_out            = if_id_pc;
    assign if_id_instruction_out   = if_id_instruction;
    assign ex_alu_result_out       = alu_result_ex;
    assign wb_writeback_data_out   = mem_wb_writeback_data;
    assign wb_rd_out               = mem_wb_rd;
    assign wb_regwrite_out         = mem_wb_RegWrite && !reset;

endmodule
