// ===== src/PC.v =====
`timescale 1ns/1ps

module PC (
    input  wire        clk,
    input  wire        reset,
    input  wire [63:0] next_pc,
    output reg  [63:0] pc
);

    always @(posedge clk) begin
        if (reset)
            pc <= 64'd0;
        else
            pc <= next_pc;
    end

endmodule

// ===== src/InstructionMemory.v =====
`timescale 1ns/1ps

module InstructionMemory #(
    parameter DEPTH = 256,
    parameter PROGRAM_WORDS = 9,
    parameter INIT_FILE = "instructions.mem"
)(
    input  wire [63:0] address,
    output reg  [31:0] instruction
);

    localparam NOP = 32'h00000013;

    reg [31:0] memory [0:DEPTH-1];
    integer i;

    // Initialize unused locations with NOP instructions,
    // then load the program from the memory file.
    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            memory[i] = NOP;

        if (PROGRAM_WORDS > 0 && PROGRAM_WORDS <= DEPTH)
            $readmemh(INIT_FILE, memory, 0, PROGRAM_WORDS-1);
    end

    // PC is a byte address. Each instruction occupies 4 bytes.
    // Therefore, the word index is address divided by 4.
    always @(*) begin
        if (address[1:0] != 2'b00 || address[63:32] != 32'd0)
            instruction = NOP;
        else if (address[31:2] < DEPTH)
            instruction = memory[address[31:2]];
        else
            instruction = NOP;
    end

endmodule

// ===== src/ControlUnit.v =====
// ============================================================
// ControlUnit.v
// 64-bit Single-Cycle RISC-V Control Unit
//
// Supported instructions:
//   R-type : add, sub, and, or, xor, sll, srl
//   I-type : addi, andi, ori, xori, slli, srli
//   Memory : ld, sd
//   Branch : beq, bne, blt, bge, bltu, bgeu
//
// ALUControl encoding (agreed project README):
//   0000 AND    0001 OR     0010 ADD
//   0011 XOR    0100 SLL    0101 SRL
//   0110 SUB    0111 SLT    1000 SLTU
//
// imm_type encoding (matches ImmediateGenerator.v):
//   00 I-Type, 01 S-Type, 10 B-Type, 11 Shift-Type
// ============================================================

module ControlUnit (
    input  [6:0] opcode,
    input  [2:0] funct3,
    input  [6:0] funct7,

    output reg       RegWrite,
    output reg       MemWrite,
    output reg       MemRead,
    output reg       ALUSrc,
    output reg       MemToReg,
    output reg       Branch,
    output reg [3:0] ALUControl,
    output reg [1:0] imm_type
);

    // RISC-V opcodes
    localparam R_TYPE = 7'b0110011;
    localparam I_TYPE = 7'b0010011;
    localparam LOAD   = 7'b0000011;
    localparam STORE  = 7'b0100011;
    localparam BRANCH_OP = 7'b1100011;

    // ALUControl values agreed by the project team
    localparam ALU_AND  = 4'b0000;
    localparam ALU_OR   = 4'b0001;
    localparam ALU_ADD  = 4'b0010;
    localparam ALU_XOR  = 4'b0011;
    localparam ALU_SLL  = 4'b0100;
    localparam ALU_SRL  = 4'b0101;
    localparam ALU_SUB  = 4'b0110;
    localparam ALU_SLT  = 4'b0111;
    localparam ALU_SLTU = 4'b1000;

    // Immediate format values (must match ImmediateGenerator.v)
    localparam IMM_I     = 2'b00;
    localparam IMM_S     = 2'b01;
    localparam IMM_B     = 2'b10;
    localparam IMM_SHIFT = 2'b11;

    always @(*) begin
        // Safe defaults: unsupported encodings cause no side effects.
        RegWrite   = 1'b0;
        MemWrite   = 1'b0;
        MemRead    = 1'b0;
        ALUSrc     = 1'b0;
        MemToReg   = 1'b0;
        Branch     = 1'b0;
        ALUControl = ALU_ADD;
        imm_type   = IMM_I;

        case (opcode)

            // R-type: add, sub, and, or, xor, sll, srl
            R_TYPE: begin
                RegWrite = 1'b1;
                ALUSrc   = 1'b0;
                case (funct3)
                    3'b000: begin // add / sub
                        if (funct7 == 7'b0000000)
                            ALUControl = ALU_ADD;
                        else if (funct7 == 7'b0100000)
                            ALUControl = ALU_SUB;
                        else
                            RegWrite = 1'b0;
                    end
                    3'b111: begin // and
                        if (funct7 == 7'b0000000)
                            ALUControl = ALU_AND;
                        else
                            RegWrite = 1'b0;
                    end
                    3'b110: begin // or
                        if (funct7 == 7'b0000000)
                            ALUControl = ALU_OR;
                        else
                            RegWrite = 1'b0;
                    end
                    3'b100: begin // xor
                        if (funct7 == 7'b0000000)
                            ALUControl = ALU_XOR;
                        else
                            RegWrite = 1'b0;
                    end
                    3'b001: begin // sll
                        if (funct7 == 7'b0000000)
                            ALUControl = ALU_SLL;
                        else
                            RegWrite = 1'b0;
                    end
                    3'b101: begin // srl
                        if (funct7 == 7'b0000000)
                            ALUControl = ALU_SRL;
                        else
                            RegWrite = 1'b0;
                    end
                    default: RegWrite = 1'b0;
                endcase
            end

            // I-type arithmetic and logical instructions
            I_TYPE: begin
                RegWrite = 1'b1;
                ALUSrc   = 1'b1;
                case (funct3)
                    3'b000: ALUControl = ALU_ADD; // addi
                    3'b111: ALUControl = ALU_AND; // andi
                    3'b110: ALUControl = ALU_OR;  // ori
                    3'b100: ALUControl = ALU_XOR; // xori

                    // RV64 shift-immediate encoding:
                    // funct7[6:1] must be zero; funct7[0] is shamt[5].
                    3'b001: begin // slli
                        if (funct7[6:1] == 6'b000000) begin
                            ALUControl = ALU_SLL;
                            imm_type   = IMM_SHIFT;
                        end else begin
                            RegWrite = 1'b0;
                        end
                    end
                    3'b101: begin // srli (not srai)
                        if (funct7[6:1] == 6'b000000) begin
                            ALUControl = ALU_SRL;
                            imm_type   = IMM_SHIFT;
                        end else begin
                            RegWrite = 1'b0;
                        end
                    end
                    default: RegWrite = 1'b0;
                endcase

                // If the I-type funct fields are unsupported, cancel all
                // instruction controls rather than leaving ALUSrc asserted.
                if (!RegWrite) begin
                    ALUSrc     = 1'b0;
                    ALUControl = ALU_ADD;
                    imm_type   = IMM_I;
                end
            end

            // Load doubleword: ld
            LOAD: begin
                if (funct3 == 3'b011) begin
                    RegWrite   = 1'b1;
                    MemRead    = 1'b1;
                    MemToReg   = 1'b1;
                    ALUSrc     = 1'b1;
                    ALUControl = ALU_ADD;
                    imm_type   = IMM_I;
                end
            end

            // Store doubleword: sd
            STORE: begin
                if (funct3 == 3'b011) begin
                    MemWrite   = 1'b1;
                    ALUSrc     = 1'b1;
                    ALUControl = ALU_ADD;
                    imm_type   = IMM_S;
                end
            end

            // Conditional branches.
            // funct3 is intentionally preserved at the instruction path so
            // Branch Logic can select the required condition:
            // 000 BEQ, 001 BNE, 100 BLT, 101 BGE, 110 BLTU, 111 BGEU.
            //
            // BEQ/BNE use SUB flags (Zero / equality).
            // BLT/BGE use signed SLT result (LessThan).
            // BLTU/BGEU use unsigned SLTU result (UnsignedLessThan).
            // BGE/BGEU invert the corresponding less-than condition in
            // Branch Logic. Branch Logic must use funct3 to select/invert.
            BRANCH_OP: begin
                case (funct3)
                    3'b000: begin // beq
                        Branch     = 1'b1;
                        ALUControl = ALU_SUB;
                        imm_type   = IMM_B;
                    end
                    3'b001: begin // bne
                        Branch     = 1'b1;
                        ALUControl = ALU_SUB;
                        imm_type   = IMM_B;
                    end
                    3'b100: begin // blt
                        Branch     = 1'b1;
                        ALUControl = ALU_SLT;
                        imm_type   = IMM_B;
                    end
                    3'b101: begin // bge
                        Branch     = 1'b1;
                        ALUControl = ALU_SLT;
                        imm_type   = IMM_B;
                    end
                    3'b110: begin // bltu
                        Branch     = 1'b1;
                        ALUControl = ALU_SLTU;
                        imm_type   = IMM_B;
                    end
                    3'b111: begin // bgeu
                        Branch     = 1'b1;
                        ALUControl = ALU_SLTU;
                        imm_type   = IMM_B;
                    end
                    default: begin
                        // Keep defaults for unsupported branch funct3.
                    end
                endcase
            end

            default: begin
                // Keep safe defaults for unsupported opcodes.
            end
        endcase
    end

endmodule

// ===== src/RegisterFile.v =====
`timescale 1ns/1ps

module RegisterFile (
    input  wire        clk,
    input  wire        RegWrite,
    input  wire [4:0]  rs1,
    input  wire [4:0]  rs2,
    input  wire [4:0]  rd,
    input  wire [63:0] write_data,
    output wire [63:0] read_data1,
    output wire [63:0] read_data2
);
    reg [63:0] registers [0:31];
    assign read_data1 = (rs1 == 5'd0) ? 64'd0 : registers[rs1];
    assign read_data2 = (rs2 == 5'd0) ? 64'd0 : registers[rs2];
    always @(posedge clk) begin
        if (RegWrite && (rd != 5'd0))
            registers[rd] <= write_data;
    end
endmodule

// ===== src/ImmediateGenerator.v =====
`timescale 1ns/1ps

module ImmediateGenerator (
    input  wire [31:0] instruction,
    input  wire [1:0]  imm_type,
    output reg  [63:0] immediate
);

    // 00 = I-Type
    // 01 = S-Type
    // 10 = B-Type
    // 11 = Shift-Type

    always @(*) begin
        case (imm_type)

            // I-Type: addi, andi, ori, xori, ld
            2'b00: begin
                immediate = {{52{instruction[31]}}, instruction[31:20]};
            end

            // S-Type: sd
            2'b01: begin
                immediate = {
                    {52{instruction[31]}},
                    instruction[31:25],
                    instruction[11:7]
                };
            end

            // B-Type: beq
            2'b10: begin
                immediate = {
                    {51{instruction[31]}},
                    instruction[31],
                    instruction[7],
                    instruction[30:25],
                    instruction[11:8],
                    1'b0
                };
            end

            // Shift-Type: slli, srli
            // RV64 shamt = instruction[25:20]
            2'b11: begin
                immediate = {58'd0, instruction[25:20]};
            end

            default: begin
                immediate = 64'd0;
            end

        endcase
    end

endmodule

// ===== src/ALU.v =====
`timescale 1ns/1ps
// =====================================================================
// ALU.v  --  Task 1: ALU & Arithmetic Logic Design
// CSC311 | Single-Cycle 64-bit RISC-V Processor
//
// Pure combinational 64-bit ALU. 4-bit ALUControl encoding aligned
// with team integration specification:
//
//   0000 AND   and, andi
//   0001 OR    or, ori
//   0010 ADD   add, addi, ld/sd address
//   0011 XOR   xor, xori
//   0100 SLL   sll, slli
//   0101 SRL   srl, srli
//   0110 SUB   sub, beq comparison
//   0111 SLT   signed less-than (blt)
//   1000 SLTU  unsigned less-than (bltu)
// =====================================================================
module ALU (
    input  wire [63:0] A,               // operand 1 (Read data 1)
    input  wire [63:0] B,               // operand 2 (Read data 2 or immediate)
    input  wire [3:0]  ALUControl,      // operation select from Control Unit
    output reg  [63:0] Result,          // ALU result
    output wire        BranchLogicZero, // 1 when Result == 0 (e.g., beq)
    output wire        Less,            // 1 when signed A < signed B (e.g., blt)
    output wire        LessUnsigned     // 1 when unsigned A < unsigned B (e.g., bltu)
);

    // ALU operation codes (team encoding)
    localparam ALU_AND  = 4'b0000;
    localparam ALU_OR   = 4'b0001;
    localparam ALU_ADD  = 4'b0010;
    localparam ALU_XOR  = 4'b0011;
    localparam ALU_SLL  = 4'b0100;
    localparam ALU_SRL  = 4'b0101;
    localparam ALU_SUB  = 4'b0110;
    localparam ALU_SLT  = 4'b0111;
    localparam ALU_SLTU = 4'b1000;

    // RV64: low 6 bits of second operand give shift amount
    wire [5:0] shamt = B[5:0];

    always @(*) begin
        case (ALUControl)
            ALU_AND : Result = A & B;
            ALU_OR  : Result = A | B;
            ALU_ADD : Result = A + B;
            ALU_XOR : Result = A ^ B;
            ALU_SLL : Result = A << shamt;
            ALU_SRL : Result = A >> shamt;
            ALU_SUB : Result = A - B;
            ALU_SLT : Result = ($signed(A) < $signed(B)) ? 64'd1 : 64'd0;
            ALU_SLTU: Result = (A < B) ? 64'd1 : 64'd0;
            default : Result = 64'd0;
        endcase
    end

    // Comparison outputs for branch / condition evaluation
    assign BranchLogicZero = (Result == 64'd0);
    assign Less            = ($signed(A) < $signed(B));
    assign LessUnsigned    = (A < B);

endmodule

// ===== src/DataMemory.v =====
`timescale 1ns/1ps

module DataMemory (
    input  wire        clk,
    input  wire        MemRead,
    input  wire        MemWrite,
    input  wire [63:0] address,
    input  wire [63:0] write_data,
    output wire [63:0] read_data
);

    // 1024 words x 64 bits = 8 KB
    reg [63:0] memory [0:1023];

    integer i;

    // Initialize memory to zero
    initial begin
        for (i = 0; i < 1024; i = i + 1) begin
            memory[i] = 64'd0;
        end
    end

    // Convert byte address to word index.
    // Each word contains 8 bytes (64 bits).
    wire [9:0] word_address;
    assign word_address = address[12:3];

    // Check 8-byte alignment and memory range.
    wire valid_address;
    assign valid_address =
        (address[2:0] == 3'b000) &&
        (address[63:13] == 51'd0);

    // Asynchronous read (LD)
    assign read_data =
        (MemRead && valid_address)
        ? memory[word_address]
        : 64'd0;

    // Synchronous write (SD)
    always @(posedge clk) begin
        if (MemWrite && valid_address) begin
            memory[word_address] <= write_data;
        end
    end

endmodule

// ===== src/BranchLogic.v =====
`timescale 1ns/1ps

module BranchLogic (
    input  wire [63:0] pc,
    input  wire [63:0] branch_immediate,
    input  wire        Branch,
    input  wire [2:0]  funct3,
    input  wire        Zero,
    input  wire        Less,
    input  wire        LessUnsigned,
    output reg         PCSrc,
    output wire [63:0] pc_plus4,
    output wire [63:0] branch_target,
    output wire [63:0] next_pc
);

    assign pc_plus4 = pc + 64'd4;
    assign branch_target = pc + branch_immediate;

    always @(*) begin
        PCSrc = 1'b0;

        if (Branch) begin
            case (funct3)
                3'b000: PCSrc = Zero;
                3'b001: PCSrc = ~Zero;
                3'b100: PCSrc = Less;
                3'b101: PCSrc = ~Less;
                3'b110: PCSrc = LessUnsigned;
                3'b111: PCSrc = ~LessUnsigned;
                default: PCSrc = 1'b0;
            endcase
        end
    end

    assign next_pc = PCSrc ? branch_target : pc_plus4;

endmodule

// ===== src/CPU.v =====
`timescale 1ns/1ps

module CPU #(
    parameter IMEM_DEPTH = 256,
    parameter PROGRAM_WORDS = 9,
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
        .RegWrite(RegWriteEnabled),
        .MemWrite(MemWriteEnabled),
        .MemRead(MemReadEnabled),
        .ALUSrc(ALUSrc),
        .MemToReg(MemToReg),
        .Branch(Branch),
        .ALUControl(ALUControl),
        .imm_type(imm_type)
    );

    // 4. Register File.
    RegisterFile register_file (
        .clk(clk),
        .RegWrite(RegWrite),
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
        .MemRead(MemRead),
        .MemWrite(MemWrite),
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
