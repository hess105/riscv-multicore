`include "control_unit_if.vh"

module control_unit(
  control_unit_if.cu cuif
);

  localparam logic [6:0]
    RType = 7'b0110011,
    IType = 7'b0010011,
    Load = 7'b0000011,
    Store = 7'b0100011,
    BType = 7'b1100011,
    Jal = 7'b1101111,
    Jalr = 7'b1100111,
    Lui = 7'b0110111,
    Auipc = 7'b0010111,
    Atomic = 7'b0101111,
    HALT = 7'b1111111;

  localparam logic [3:0]
    SLL = 4'b0000,
    SRL = 4'b0001,
    SRA = 4'b0010,
    ADD = 4'b0011,
    SUB = 4'b0100,
    AND = 4'b0101,
    OR = 4'b0110,
    XOR = 4'b0111,
    SLT = 4'b1010,
    SLTU = 4'b1011;

  always_comb begin
    // Default Values
    cuif.Jump = 1'b0;
    cuif.Branch = 1'b0;
    cuif.FlagSel = 3'b000;
    cuif.Jalr = 1'b0;
    cuif.ALUOp = ADD; 
    cuif.ALUSrcA = 2'b00;
    cuif.ALUSrcB = 1'b0;
    cuif.MemToReg = 1'b0; 
    cuif.RegWrite = 1'b0;
    cuif.MemRead = 1'b0;
    cuif.MemWrite = 1'b0;
    cuif.halt = 1'b0;
    cuif.PcToReg = 1'b0;
    cuif.datomic = 1'b0;

    // OP Codes Case
    casez (cuif.instr[6:0])

      // R-Type Instructions
      RType: begin
        cuif.RegWrite = 1'b1;
        cuif.ALUSrcB  = 1'b0; 
        unique case (cuif.instr[14:12])
          3'b111: cuif.ALUOp = AND;
          3'b110: cuif.ALUOp = OR;
          3'b100: cuif.ALUOp = XOR;
          3'b001: cuif.ALUOp = SLL;
          3'b010: cuif.ALUOp = SLT;
          3'b011: cuif.ALUOp = SLTU;

          3'b000: begin
            if (cuif.instr[31:25] == 7'b0100000) begin
                cuif.ALUOp = SUB;
            end else begin
                cuif.ALUOp = ADD;
            end
          end

          3'b101: begin
            if (cuif.instr[31:25] == 7'b0100000) begin
                cuif.ALUOp = SRA;
            end else begin
                cuif.ALUOp = SRL;
            end
          end
          default: ;
        endcase
      end

      // I-Type
      IType: begin
        cuif.RegWrite = 1'b1;
        cuif.ALUSrcB  = 1'b1;
        unique case (cuif.instr[14:12])
          3'b111: cuif.ALUOp = AND; // ANDI
          3'b110: cuif.ALUOp = OR; // ORI
          3'b100: cuif.ALUOp = XOR; // XORI
          3'b001: cuif.ALUOp = SLL; // SLLI
          3'b010: cuif.ALUOp = SLT; // SLTI
          3'b011: cuif.ALUOp = SLTU; // SLTIU
          3'b000: cuif.ALUOp = ADD; // ADDI

          3'b101: begin
            if (cuif.instr[31:25] == 7'b0100000) begin
                cuif.ALUOp = SRA; // SRAI
            end else begin
                cuif.ALUOp = SRL; // SRLI
            end
          end
          default: ;
        endcase
      end

      // LW
      Load: begin
        cuif.RegWrite = 1'b1;
        cuif.MemRead = 1'b1;
        cuif.MemToReg = 1'b1;
        cuif.ALUSrcB = 1'b1;
        cuif.ALUOp = ADD;
      end

      // SW
      Store: begin
        cuif.MemWrite = 1'b1;
        cuif.ALUSrcB = 1'b1;
        cuif.ALUOp = ADD;
      end

      // BType
      BType: begin
        cuif.Branch = 1'b1;
        cuif.ALUSrcB = 1'b0;
        cuif.ALUOp = SUB;

        unique case (cuif.instr[14:12])
          3'b000:  cuif.FlagSel = 3'b000; // Zero
          3'b001:  cuif.FlagSel = 3'b001; // ~Zero
          3'b100:  cuif.FlagSel = 3'b010; // (Neg ^ Overflow)
          3'b101:  cuif.FlagSel = 3'b011; // ~(Neg ^ Overflow)
          3'b110: cuif.FlagSel = 3'b100; // a<b
          3'b111: cuif.FlagSel = 3'b101; // ~(a<b)
          default: cuif.FlagSel = 3'b000; // def
        endcase
      end

      // Jal
      Jal: begin
        cuif.Jump = 1'b1;
        cuif.PcToReg = 1'b1;
        cuif.RegWrite = 1'b1;
      end

      // Jalr
      Jalr: begin
        cuif.Jump = 1'b1;
        cuif.Jalr = 1'b1;
        cuif.RegWrite = 1'b1;
        cuif.PcToReg = 1'b1;
        cuif.ALUSrcB = 1'b1;
        cuif.ALUOp = ADD;
      end

      // Lui
      Lui: begin
        cuif.RegWrite = 1'b1;
        cuif.ALUSrcA = 2'b11;
        cuif.ALUSrcB = 1'b1;
        cuif.ALUOp = ADD;
      end

      // Auipc
      Auipc: begin
        cuif.RegWrite = 1'b1;
        cuif.ALUSrcA = 2'b10;
        cuif.ALUSrcB = 1'b1;
        cuif.ALUOp = ADD;
      end

      // LR/SC
      Atomic: begin
          cuif.ALUSrcB = 1'b1;
          cuif.ALUOp = ADD;
          cuif.RegWrite = 1'b1;
          cuif.MemToReg = 1'b1;
          cuif.datomic = 1'b1;
          if (cuif.instr[31:27] == 5'b00010) begin 
              // LR
              cuif.MemRead = 1'b1;
          end 
          else if (cuif.instr[31:27] == 5'b00011) begin 
              // SC
              cuif.MemWrite = 1'b1;
          end
      end

      // HALT 
      HALT: begin
        cuif.halt = 1'b1;
      end

      default: ; // 
    endcase
  end

endmodule