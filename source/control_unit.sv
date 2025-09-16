// This is the control unit of our 

// The purpose of this is to tell the Request block when we have completed
// a D-request or I-request and tell the CPU that we are ready to continue to the next block.

// This will be done through the following method

// When access is complete, The corresponding I-Ready or D-Ready flag should
// be asserted.

// Then correspondingly, the Request block will de-assert the D-Request or I-Request Flag
// Generally though, the I-Request flag will never be de-asserted in the request unit as
// a D-Reuqest will take priority and if no D-Request we will always want to read the next cuif.instruction

// This this arbiter will work by seeing if there is a D-Request and if not, doing and I-Request.
// The only time this will not be the case is during a Halt and thus nothing will be requested...

// This will be fully combinational logic...

// Thus this implementation will provide the connection between the iREN and dREN and choose which one to do...

// So what will we need. We need to see if we are a read or store request, if neither, we will assume cuif.instruction
// We can just decide this in the datapath and use a signal named d-request

typedef enum logic [6:0] {  
    RType = 7'b0110011,
    IType = 7'b0010011,
    IType_LW = 7'b0000011,
    SType = 7'b0100011,
    BType = 7'b1100011,
    JType_JAL = 7'b1101111,
    JType_JALR = 7'b1100111,
    UType_LUI = 7'b0110111,
    UType_AUIPC = 7'b0010111,
    HALT = 7'b1111111
} instr_opcode;

typedef enum logic [3:0] {
    SLL = 4'b0000,
    SRL = 4'b0001,
    SRA = 4'b0010,
    ADD = 4'b0011,
    SUB = 4'b0100,
    AND = 4'b0101,
    OR = 4'b0110,
    XOR = 4'b0111,
    SLT = 4'b1010,
    SLTU = 4'b1011
} aluop_codes;

`include "control_unit_if.vh"

module control_unit(
    control_unit_if.cu cuif
);

always_comb begin
    // Case statement for all data paths

    // Defaults to avoid latching
    cuif.Jump = 1'b0; // Default to no jump
    cuif.Branch = 1'b0; // Default to no branch
    cuif.FlagSel = 3'b000; // Default to ALU is_zero
    cuif.Jalr = 1'b0; // Default to using PC instead of rdat1
    cuif.ALUOp = 4'b0011; // Default to add for ease
    cuif.ALUSrcA = 2'b00; // Default to rdat1
    cuif.ALUSrcB = 1'b0; // Default to rdat2
    cuif.MemToReg = 1'b0; // Default to ALU Output
    cuif.RegWrite = 1'b0; // Default to no write
    cuif.MemRead = 1'b0; // Default to no memory reading
    cuif.MemWrite = 1'b0; // Default to no memory writing

    casez (cuif.instr[6:0])

        // ###################
        // R-Type Instructions
        // ###################
        RType: begin

            // Generic R-Type Controls
                
            //cuif.Jump = 1'b0; // Default to no jump
            //cuif.Branch = 1'b0; // Default to no branch
            //cuif.FlagSel = 3'b000; // Default to ALU is_zero
            //cuif.Jalr = 1'b0; // Default to using PC instead of rdat1
            //cuif.ALUOp = 4'b0011; // Default to add for ease
            //cuif.ALUSrcA = 2'b00; // Default to rdat1
            //cuif.ALUSrcB = 1'b0; // Default to rdat2
            //cuif.MemToReg = 1'b0; // Default to ALU Output
            cuif.RegWrite = 1'b1;
            //cuif.MemRead = 1'b0; // Default to no memory reading
            //cuif.MemWrite = 1'b0; // Default to no memory writing

            // Sort by Funct3
            casez (cuif.instr[14:12])
                3'h4 : cuif.ALUOp = XOR; // XOR
                3'h6 : cuif.ALUOp = OR; // OR
                3'h7 : cuif.ALUOp = AND; // AND
                3'h1 : cuif.ALUOp = SLL; // SLL
                3'h2 : cuif.ALUOp = SLT; // SLT
                3'h3 : cuif.ALUOp = SLTU; //SLTU

                // Further Funct7 check for ADD or SUB
                3'h0 : begin
                    if (cuif.instr[31:25] == 7'h00) begin
                        cuif.ALUOp = ADD; // ADD
                    end else if (cuif.instr[31:25] == 7'h20) begin
                        cuif.ALUOp = SUB; // SUB
                    end
                end

                // Further Funct7 check for SRL or SRA
                3'h5 : begin
                    if (cuif.instr[31:25] == 7'h00) begin
                        cuif.ALUOp = SRL; //SRL
                    end else if (cuif.instr[31:25] == 7'h20) begin
                        cuif.ALUOp = SRA; // SRA
                    end
                end
            endcase
        end

        // ###################
        // R-Type Instructions
        // ###################
        IType : begin

            // Generic I-Type Controls
            //cuif.Jump = 1'b0; // Default to no jump
            //cuif.Branch = 1'b0; // Default to no branch
            //cuif.FlagSel = 3'b000; // Default to ALU is_zero
            //cuif.Jalr = 1'b0; // Default to using PC instead of rdat1
            //cuif.ALUOp = 4'b0011; // Default to add for ease
            //cuif.ALUSrcA = 2'b00; // Default to rdat1
            cuif.ALUSrcB = 1'b1;
            //cuif.MemToReg = 1'b0; // Default to ALU Output
            cuif.RegWrite = 1'b1;
            //cuif.MemRead = 1'b0; // Default to no memory reading
            //cuif.MemWrite = 1'b0; // Default to no memory writing

            casez(cuif.instr[14:12])
                3'h0 : cuif.ALUOp = ADD; //ADDI
                3'h4 : cuif.ALUOp = XOR; //XORI
                3'h6 : cuif.ALUOp = OR; //ORI
                3'h7 : cuif.ALUOp = AND; //ANDI
                3'h1 : cuif.ALUOp = SLL; //SLLI
                3'h2 : cuif.ALUOp = SLT; //SLTI
                3'h3 : cuif.ALUOp = SLTU; //SLTIU

                // Further Funct7 Check for SRL or SRA
                3'h5 : begin
                    if (cuif.instr[31:25] == 7'h00) begin
                        cuif.ALUOp = SRL; // SRLI
                    end else if (cuif.instr[31:25] == 7'h20) begin
                        cuif.ALUOp = SRA; // SRAI
                    end
                end
            endcase
        end

        // ###################
        // S-Type Instructions
        // ###################
        SType : begin
            
            // SW (only option)

            // Generic S-Type Controls
            //cuif.Jump = 1'b0; // Default to no jump
            //cuif.Branch = 1'b0; // Default to no branch
            //cuif.FlagSel = 3'b000; // Default to ALU is_zero
            //cuif.Jalr = 1'b0; // Default to using PC instead of rdat1
            //cuif.ALUOp = 4'b0011; // Default to add for ease
            //cuif.ALUSrcA = 2'b00; // Default to rdat1
            cuif.ALUSrcB = 1'b1; 
            //cuif.MemToReg = 1'b0; // Default to ALU Output
            //cuif.RegWrite = 1'b0; // Default to no write
            //cuif.MemRead = 1'b0; // Default to no memory reading
            cuif.MemWrite = 1'b1;
        end

        // ######################
        // I-Type-LW Instructions
        // ######################
        IType_LW : begin

            // LW (only option)

            // Generic I-Type-LW Controls
            //cuif.Jump = 1'b0; // Default to no jump
            //cuif.Branch = 1'b0; // Default to no branch
            //cuif.FlagSel = 3'b000; // Default to ALU is_zero
            //cuif.Jalr = 1'b0; // Default to using PC instead of rdat1
            //cuif.ALUOp = 4'b0011; // Default to add for ease
            //cuif.ALUSrcA = 2'b00; // Default to rdat1
            cuif.ALUSrcB = 1'b1;
            cuif.MemToReg = 1'b1;
            cuif.RegWrite = 1'b1;
            cuif.MemRead = 1'b1;
            //cuif.MemWrite = 1'b0; // Default to no memory writing
        end

        // ###################
        // B-Type Instructions
        // ###################
        BType : begin

            // Generic B-Type Controls
            //cuif.Jump = 1'b0; // Default to no jump
            cuif.Branch = 1'b1;
            //cuif.FlagSel = 3'b000; // Case Dependent
            //cuif.Jalr = 1'b0; // Default to using PC instead of rdat1
            cuif.ALUOp = SUB;
            //cuif.ALUSrcA = 2'b00; // Default to rdat1
            //cuif.ALUSrcB = 1'b0; // Default to rdat2
            //cuif.MemToReg = 1'b0; // Default to ALU Output
            //cuif.RegWrite = 1'b0; // Default to no write
            //cuif.MemRead = 1'b0; // Default to no memory reading
            //cuif.MemWrite = 1'b0; // Default to no memory writing

            casez(cuif.instr[14:12])
                3'h0 : cuif.FlagSel = 3'h0; // BEQ - Zero Flag
                3'h1 : cuif.FlagSel = 3'h1; // BNE - ~Zero Flag
                3'h4 : cuif.FlagSel = 3'h2; // BLT - (Neg ^ Overflow)
                3'h5 : cuif.FlagSel = 3'h3; // BGE - ~(Neg Flag ^ Overflow)
                3'h6 : cuif.FlagSel = 3'h4; // BLTU - (a<b)
                3'h7 : cuif.FlagSel = 3'h5; // BGEU - ~(a<b)
            endcase
        end

        // ######################
        // J-Type-JAL Instruction
        // ######################

        JType_JAL : begin

            // Jal only option

            // J-Type-JAL Controls
            cuif.Jump = 1'b1; // Default to no jump
            //cuif.Branch = 1'b0; // Default to no branch
            //cuif.FlagSel = 3'b000; // Default to ALU is_zero
            //cuif.Jalr = 1'b0; // Default to using PC instead of rdat1
            //cuif.ALUOp = 4'b0011; // Default to add for ease
            //cuif.ALUSrcA = 2'b00; // Default to rdat1
            //cuif.ALUSrcB = 1'b0; // Default to rdat2
            //cuif.MemToReg = 1'b0; // Default to ALU Output
            //cuif.RegWrite = 1'b0; // Default to no write
            //cuif.MemRead = 1'b0; // Default to no memory reading
            //cuif.MemWrite = 1'b0; // Default to no memory writing
        end

        // #######################
        // J-Type-JALR Instruction
        // #######################
        JType_JALR : begin

            // Jalr only option

            // J-Type-JALR Controls
            cuif.Jump = 1'b1;
            //cuif.Branch = 1'b0; // Default to no branch
            //cuif.FlagSel = 3'b000; // Default to ALU is_zero
            cuif.Jalr = 1'b1;
            //cuif.ALUOp = 4'b0011; // Default to add for ease
            //cuif.ALUSrcA = 2'b00; // Default to rdat1
            //cuif.ALUSrcB = 1'b0; // Default to rdat2
            //cuif.MemToReg = 1'b0; // Default to ALU Output
            //cuif.RegWrite = 1'b0; // Default to no write
            //cuif.MemRead = 1'b0; // Default to no memory reading
            //cuif.MemWrite = 1'b0; // Default to no memory writing
        end

        // ######################
        // U-Type-LUI Instruction
        // ######################
        UType_LUI : begin

            // LUI only option

            // U-Type-LUI Controls
            //cuif.Jump = 1'b0; // Default to no jump
            //cuif.Branch = 1'b0; // Default to no branch
            //cuif.FlagSel = 3'b000; // Default to ALU is_zero
            //cuif.Jalr = 1'b0; // Default to using PC instead of rdat1
            // cuif.ALUOp = ADD; // Default
            cuif.ALUSrcA = 2'b11; // Set to 0
            cuif.ALUSrcB = 1'b1; // IMM GEN will do shifting
            //cuif.MemToReg = 1'b0; // Default to ALU Output
            cuif.RegWrite = 1'b1; // Default to no write
            //cuif.MemRead = 1'b0; // Default to no memory reading
            //cuif.MemWrite = 1'b0; // Default to no memory writing
        end

        // ########################
        // U-Type-AUIPC Instruction
        // ########################
        UType_AUIPC : begin

            // AUIPC only option

            // U-Type-AUIPC Controls
            //cuif.Jump = 1'b0; // Default to no jump
            //cuif.Branch = 1'b0; // Default to no branch
            //cuif.FlagSel = 3'b000; // Default to ALU is_zero
            //cuif.Jalr = 1'b0; // Default to using PC instead of rdat1
            //cuif.ALUOp = 4'b0011; // Default to add for ease
            cuif.ALUSrcA = 2'b10; // Set to pc
            cuif.ALUSrcB = 1'b1; // Set to imm
            //cuif.MemToReg = 1'b0; // Default to ALU Output
            cuif.RegWrite = 1'b1;
            //cuif.MemRead = 1'b0; // Default to no memory reading
            //cuif.MemWrite = 1'b0; // Default to no memory writing

        end

        // ################
        // HALT Instruction
        // ################
        HALT : begin

            // Unsure what to do on halts

            // Halt Instruction Control
            //cuif.Jump = 1'b0; // Default to no jump
            //cuif.Branch = 1'b0; // Default to no branch
            //cuif.FlagSel = 3'b000; // Default to ALU is_zero
            //cuif.Jalr = 1'b0; // Default to using PC instead of rdat1
            //cuif.ALUOp = 4'b0011; // Default to add for ease
            //cuif.ALUSrcA = 2'b00; // Default to rdat1
            //cuif.ALUSrcB = 1'b0; // Default to rdat2
            //cuif.MemToReg = 1'b0; // Default to ALU Output
            //cuif.RegWrite = 1'b0; // Default to no write
            //cuif.MemRead = 1'b0; // Default to no memory reading
            //cuif.MemWrite = 1'b0; // Default to no memory writing
        end
    endcase

end

endmodule