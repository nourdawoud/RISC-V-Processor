`timescale 1ns/1ps

module CPU #(
    parameter IMEM_DEPTH = 256,
    parameter PROGRAM_WORDS = 22,
    parameter IMEM_FILE = "instructions.mem"
)(
    input  wire        clk,
    input  wire        reset,

    // Debug outputs for simulation and waveform inspection.
    output wire [63:0] pc_out,
    output wire [31:0] instruction_out,
    output wire [63:0] rs1_data_out,
    output wire [63:0] rs2_data_out,
    output wire [63:0] immediate_out,
    output wire [63:0] alu_result_out,
    output wire [63:0] memory_read_data_out,
    output wire [63:0] writeback_data_out,
    output wire [63:0] next_pc_out,
    output wire [3:0]  alu_control_out,
    output wire        reg_write_out,
    output wire        mem_read_out,
    output wire        mem_write_out,
    output wire        branch_out,
    output wire        pcsrc_out
);

    // Instruction fields.
    wire [6:0] opcode;
    wire [4:0] rd;
    wire [2:0] funct3;
    wire [4:0] rs1;
    wire [4:0] rs2;
    wire [6:0] funct7;

    // Main control signals.
    wire RegWrite;
    wire MemWrite;
    wire MemRead;
    wire ALUSrc;
    wire MemToReg;
    wire Branch;
    wire [3:0] ALUControl;
    wire [1:0] imm_type;

    // Suppress architectural writes while the CPU is in reset.
    wire RegWriteEnabled;
    wire MemReadEnabled;
    wire MemWriteEnabled;

    assign RegWriteEnabled = RegWrite && !reset;
    assign MemReadEnabled  = MemRead && !reset;
    assign MemWriteEnabled = MemWrite && !reset;

    // Datapath signals.
    wire [63:0] pc_current;
    wire [31:0] instruction;
    wire [63:0] read_data1;
    wire [63:0] read_data2;
    wire [63:0] immediate;
    wire [63:0] alu_operand_b;
    wire [63:0] alu_result;
    wire Zero;
    wire Less;
    wire LessUnsigned;
    wire [63:0] memory_read_data;
    wire [63:0] writeback_data;
    wire PCSrc;
    wire [63:0] pc_plus4;
    wire [63:0] branch_target;
    wire [63:0] next_pc;

    // Decode instruction fields.
    assign opcode = instruction[6:0];
    assign rd     = instruction[11:7];
    assign funct3 = instruction[14:12];
    assign rs1    = instruction[19:15];
    assign rs2    = instruction[24:20];
    assign funct7 = instruction[31:25];

    // 1. Program Counter.
    PC pc_register (
        .clk(clk),
        .reset(reset),
        .next_pc(next_pc),
        .pc(pc_current)
    );

    // 2. Instruction Memory.
    InstructionMemory #(
        .DEPTH(IMEM_DEPTH),
        .PROGRAM_WORDS(PROGRAM_WORDS),
        .INIT_FILE(IMEM_FILE)
    ) instruction_memory (
        .address(pc_current),
        .instruction(instruction)
    );

    // 3. Control Unit.
    ControlUnit control_unit (
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .RegWrite(RegWrite),
        .MemWrite(MemWrite),
        .MemRead(MemRead),
        .ALUSrc(ALUSrc),
        .MemToReg(MemToReg),
        .Branch(Branch),
        .ALUControl(ALUControl),
        .imm_type(imm_type)
    );

    // 4. Register File.
    RegisterFile register_file (
        .clk(clk),
        .reset(reset),
        .RegWrite(RegWriteEnabled),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .write_data(writeback_data),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // 5. Immediate Generator.
    ImmediateGenerator immediate_generator (
        .instruction(instruction),
        .imm_type(imm_type),
        .immediate(immediate)
    );

    // ALU input selection.
    assign alu_operand_b = ALUSrc ? immediate : read_data2;

    // 6. Arithmetic Logic Unit.
    ALU alu (
        .A(read_data1),
        .B(alu_operand_b),
        .ALUControl(ALUControl),
        .Result(alu_result),
        .BranchLogicZero(Zero),
        .Less(Less),
        .LessUnsigned(LessUnsigned)
    );

    // 7. Data Memory.
    // For SD, write the original rs2 register value, not the ALU's
    // selected B input (which is the store immediate).
    DataMemory data_memory (
        .clk(clk),
        .MemRead(MemReadEnabled),
        .MemWrite(MemWriteEnabled),
        .address(alu_result),
        .write_data(read_data2),
        .read_data(memory_read_data)
    );

    // Write-back selection: memory data for LD, otherwise ALU result.
    assign writeback_data = MemToReg ? memory_read_data : alu_result;

    // 8. Branch Logic and next-PC selection.
    BranchLogic branch_logic (
        .pc(pc_current),
        .branch_immediate(immediate),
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

    // Expose useful internal signals for simulation.
    assign pc_out               = pc_current;
    assign instruction_out     = instruction;
    assign rs1_data_out         = read_data1;
    assign rs2_data_out         = read_data2;
    assign immediate_out        = immediate;
    assign alu_result_out       = alu_result;
    assign memory_read_data_out = memory_read_data;
    assign writeback_data_out   = writeback_data;
    assign next_pc_out          = next_pc;
    assign alu_control_out      = ALUControl;
    assign reg_write_out        = RegWriteEnabled;
    assign mem_read_out         = MemReadEnabled;
    assign mem_write_out        = MemWriteEnabled;
    assign branch_out           = Branch;
    assign pcsrc_out            = PCSrc;

endmodule
