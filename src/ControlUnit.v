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
