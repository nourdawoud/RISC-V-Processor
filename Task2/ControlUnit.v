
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
    output reg [3:0] ALUControl
);

    // RISC-V Opcodes
    localparam R_TYPE = 7'b0110011;
    localparam I_TYPE = 7'b0010011;
    localparam LOAD   = 7'b0000011;
    localparam STORE  = 7'b0100011;
    localparam BRANCH = 7'b1100011;

    // ALU Operation Codes
    localparam ALU_ADD = 4'b0000;
    localparam ALU_SUB = 4'b0001;
    localparam ALU_AND = 4'b0010;
    localparam ALU_OR  = 4'b0011;
    localparam ALU_XOR = 4'b0100;
    localparam ALU_SLL = 4'b0101;
    localparam ALU_SRL = 4'b0110;
    localparam ALU_SLT = 4'b0111;

    always @(*) begin

        // Default control signals
        RegWrite   = 1'b0;
        MemWrite   = 1'b0;
        MemRead    = 1'b0;
        ALUSrc     = 1'b0;
        MemToReg   = 1'b0;
        Branch     = 1'b0;
        ALUControl = ALU_ADD;

        case (opcode)

            // =================================
            // R-TYPE INSTRUCTIONS
            // =================================
            R_TYPE: begin
                RegWrite = 1'b1;
                ALUSrc   = 1'b0;

                case (funct3)

                    3'b000: begin
                        if (funct7 == 7'b0000000)
                            ALUControl = ALU_ADD;
                        else if (funct7 == 7'b0100000)
                            ALUControl = ALU_SUB;
                        else
                            RegWrite = 1'b0;
                    end

                    3'b111: begin
                        if (funct7 == 7'b0000000)
                            ALUControl = ALU_AND;
                        else
                            RegWrite = 1'b0;
                    end

                    3'b110: begin
                        if (funct7 == 7'b0000000)
                            ALUControl = ALU_OR;
                        else
                            RegWrite = 1'b0;
                    end

                    3'b100: begin
                        if (funct7 == 7'b0000000)
                            ALUControl = ALU_XOR;
                        else
                            RegWrite = 1'b0;
                    end

                    3'b001: begin
                        if (funct7 == 7'b0000000)
                            ALUControl = ALU_SLL;
                        else
                            RegWrite = 1'b0;
                    end

                    3'b101: begin
                        if (funct7 == 7'b0000000)
                            ALUControl = ALU_SRL;
                        else
                            RegWrite = 1'b0;
                    end

                    default: RegWrite = 1'b0;

                endcase
            end

            // =================================
            // I-TYPE ARITHMETIC INSTRUCTIONS
            // =================================
            I_TYPE: begin
                RegWrite = 1'b1;
                ALUSrc   = 1'b1;

                case (funct3)

                    3'b000: ALUControl = ALU_ADD; // addi
                    3'b111: ALUControl = ALU_AND; // andi
                    3'b110: ALUControl = ALU_OR;  // ori
                    3'b100: ALUControl = ALU_XOR; // xori

                    // slli
                    3'b001: begin
                        if (funct7 == 7'b0000000)
                            ALUControl = ALU_SLL;
                        else
                            RegWrite = 1'b0;
                    end

                    // srli
                    3'b101: begin
                        if (funct7 == 7'b0000000)
                            ALUControl = ALU_SRL;
                        else
                            RegWrite = 1'b0;
                    end

                    default: RegWrite = 1'b0;

                endcase
            end

            // =================================
            // LOAD DOUBLEWORD (ld)
            // =================================
            LOAD: begin
                if (funct3 == 3'b011) begin
                    RegWrite   = 1'b1;
                    MemRead    = 1'b1;
                    MemToReg   = 1'b1;
                    ALUSrc     = 1'b1;
                    ALUControl = ALU_ADD;
                end
            end

            // =================================
            // STORE DOUBLEWORD (sd)
            // =================================
            STORE: begin
                if (funct3 == 3'b011) begin
                    MemWrite   = 1'b1;
                    ALUSrc     = 1'b1;
                    ALUControl = ALU_ADD;
                end
            end

            // =================================
            // BRANCH INSTRUCTIONS
            // =================================
            BRANCH: begin
                case (funct3)

                    // beq
                    3'b000: begin
                        Branch     = 1'b1;
                        ALUControl = ALU_SUB;
                    end

                    // blt
                    3'b100: begin
                        Branch     = 1'b1;
                        ALUControl = ALU_SLT;
                    end

                    default: begin
                        Branch = 1'b0;
                    end

                endcase
            end

            // =================================
            // UNSUPPORTED INSTRUCTION
            // =================================
            default: begin
                RegWrite   = 1'b0;
                MemWrite   = 1'b0;
                MemRead    = 1'b0;
                ALUSrc     = 1'b0;
                MemToReg   = 1'b0;
                Branch     = 1'b0;
                ALUControl = ALU_ADD;
            end

        endcase
    end

endmodule
