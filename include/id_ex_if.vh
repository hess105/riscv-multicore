/*
  Instruction Decode / Execution Register Interface
*/

`ifndef ID_EX_VH
`define ID_EX_VH

`include "cpu_types_pkg.vh"

interface id_ex_if;

  import cpu_types_pkg::*;

  // Write Enable and Flush Control
  logic enable, flush;

  logic halt_in, halt_out;

  // From IFID Register
  word_t pc_in, pc_out;
  word_t instr_in, instr_out;

  // From CPU Registers / Instruction Deocde
  word_t rdat1_in, rdat1_out;
  word_t rdat2_in, rdat2_out;
  logic [4:0] rd_in, rd_out;
  logic [4:0] rs1_in, rs1_out;
  logic [4:0] rs2_in, rs2_out;

  // From IMM Generation
  word_t imm_in, imm_out;

  // From Control Unit
  logic RegWrite_in, RegWrite_out;
  logic MemToReg_in, MemToReg_out;
  logic MemRead_in, MemRead_out;
  logic MemWrite_in, MemWrite_out;
  logic PcToReg_in, PcToReg_out;
  logic Jump_in, Jump_out;
  logic Jalr_in, Jalr_out;
  logic Branch_in, Branch_out;
  logic Datomic_in, Datomic_out;
  
  logic [3:0] ALUOp_in, ALUOp_out;
  logic [3:0] FlagSel_in, FlagSel_out;

  logic [1:0] ALUSrcA_in, ALUSrcA_out;
  logic ALUSrcB_in, ALUSrcB_out;

  // Target Signals
  word_t br_target_in, br_target_out;
  word_t jal_target_in, jal_target_out;
  word_t jalr_target_in, jalr_target_out;

  // idex file ports
  modport idex (
    input  enable, flush, halt_in, pc_in, instr_in, rdat1_in, rdat2_in, rd_in, rs1_in, rs2_in, imm_in,
           RegWrite_in, MemToReg_in, MemRead_in, MemWrite_in, PcToReg_in, Datomic_in, Jump_in, Jalr_in, Branch_in,
           ALUOp_in, FlagSel_in, ALUSrcA_in, ALUSrcB_in, br_target_in, jal_target_in, jalr_target_in, 
    output halt_out, pc_out, instr_out, rdat1_out, rdat2_out, rd_out, rs1_out, rs2_out, imm_out,
           RegWrite_out, MemToReg_out, MemRead_out, MemWrite_out, PcToReg_out, Datomic_out, Jump_out, Jalr_out, Branch_out,
           ALUOp_out, FlagSel_out, ALUSrcA_out, ALUSrcB_out, br_target_out, jal_target_out, jalr_target_out
  );

  // idex file tb
  modport tb (
    output enable, flush, halt_in, pc_in, instr_in, rdat1_in, rdat2_in, rd_in, rs1_in, rs2_in, imm_in,
           RegWrite_in, MemToReg_in, MemRead_in, MemWrite_in, PcToReg_in, Datomic_in, Jump_in, Jalr_in, Branch_in,
           ALUOp_in, FlagSel_in, ALUSrcA_in, ALUSrcB_in, br_target_in, jal_target_in, jalr_target_in,
    input  halt_out, pc_out, instr_out, rdat1_out, rdat2_out, rd_out, rs1_out, rs2_out, imm_out,
           RegWrite_out, MemToReg_out, MemRead_out, MemWrite_out, PcToReg_out, Datomic_out, Jump_out, Jalr_out, Branch_out,
           ALUOp_out, FlagSel_out, ALUSrcA_out, ALUSrcB_out, br_target_out, jal_target_out, jalr_target_out
  );

endinterface

`endif