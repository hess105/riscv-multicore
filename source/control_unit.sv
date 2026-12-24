/*
  Instruction decoder. Everything defaults to "do nothing", so an all-zero
  bubble or an unknown opcode has no effect.
*/
`include "control_unit_if.vh"
`include "cpu_types_pkg.vh"

module control_unit (
  control_unit_if.cu cuif
);
  import cpu_types_pkg::*;

  logic [6:0] opcode;
  logic [2:0] funct3;
  logic       alt;  // funct7 = 0100000 selects sub / sra

  assign opcode = cuif.instr[6:0];
  assign funct3 = cuif.instr[14:12];
  assign alt    = cuif.instr[31:25] == 7'b0100000;

  // ALU operation shared by register and immediate forms
  aluop_t arith_op;
  always_comb begin
    case (funct3)
      3'b000:  arith_op = (alt && opcode == RTYPE) ? ALU_SUB : ALU_ADD;  // there is no subi
      3'b001:  arith_op = ALU_SLL;
      3'b010:  arith_op = ALU_SLT;
      3'b011:  arith_op = ALU_SLTU;
      3'b100:  arith_op = ALU_XOR;
      3'b101:  arith_op = alt ? ALU_SRA : ALU_SRL;
      3'b110:  arith_op = ALU_OR;
      default: arith_op = ALU_AND;
    endcase
  end

  always_comb begin
    cuif.Jump     = 1'b0;
    cuif.Jalr     = 1'b0;
    cuif.Branch   = 1'b0;
    cuif.FlagSel  = 3'b000;
    cuif.ALUOp    = ALU_ADD;
    cuif.ALUSrcA  = 2'b00;  // 00 rs1, 01 imm, 10 pc, 11 zero
    cuif.ALUSrcB  = 1'b0;   // 0 rs2, 1 imm
    cuif.PcToReg  = 1'b0;
    cuif.MemToReg = 1'b0;
    cuif.RegWrite = 1'b0;
    cuif.MemRead  = 1'b0;
    cuif.MemWrite = 1'b0;
    cuif.datomic  = 1'b0;
    cuif.halt     = 1'b0;

    case (opcode)
      RTYPE: begin
        cuif.RegWrite = 1'b1;
        cuif.ALUOp    = arith_op;
      end

      ITYPE: begin
        cuif.RegWrite = 1'b1;
        cuif.ALUSrcB  = 1'b1;
        cuif.ALUOp    = arith_op;
      end

      ITYPE_LW: begin
        cuif.RegWrite = 1'b1;
        cuif.MemRead  = 1'b1;
        cuif.MemToReg = 1'b1;
        cuif.ALUSrcB  = 1'b1;
      end

      STYPE: begin
        cuif.MemWrite = 1'b1;
        cuif.ALUSrcB  = 1'b1;
      end

      BTYPE: begin
        cuif.Branch = 1'b1;
        cuif.ALUOp  = ALU_SUB;
        case (funct3)
          BEQ:     cuif.FlagSel = 3'b000;
          BNE:     cuif.FlagSel = 3'b001;
          BLT:     cuif.FlagSel = 3'b010;
          BGE:     cuif.FlagSel = 3'b011;
          BLTU:    cuif.FlagSel = 3'b100;
          BGEU:    cuif.FlagSel = 3'b101;
          default: cuif.FlagSel = 3'b000;
        endcase
      end

      JAL: begin
        cuif.Jump     = 1'b1;
        cuif.PcToReg  = 1'b1;
        cuif.RegWrite = 1'b1;
      end

      JALR: begin
        cuif.Jump     = 1'b1;
        cuif.Jalr     = 1'b1;
        cuif.PcToReg  = 1'b1;
        cuif.RegWrite = 1'b1;
        cuif.ALUSrcB  = 1'b1;
      end

      LUI: begin
        cuif.RegWrite = 1'b1;
        cuif.ALUSrcA  = 2'b11;
        cuif.ALUSrcB  = 1'b1;
      end

      AUIPC: begin
        cuif.RegWrite = 1'b1;
        cuif.ALUSrcA  = 2'b10;
        cuif.ALUSrcB  = 1'b1;
      end

      LR_SC: begin
        cuif.RegWrite = 1'b1;
        cuif.MemToReg = 1'b1;
        cuif.ALUSrcB  = 1'b1;  // the immediate is 0, so the address is rs1
        cuif.datomic  = 1'b1;
        cuif.MemRead  = cuif.instr[31:27] == LR;
        cuif.MemWrite = cuif.instr[31:27] == SC;
      end

      HALT: cuif.halt = 1'b1;

      default: ;
    endcase
  end

endmodule
