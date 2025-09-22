/*
  ID/EX Register Interface
*/

`ifndef ID_EX_VH
`define ID_EX_VH

// all types
`include "cpu_types_pkg.vh"

interface id_ex_if;
  // import types
  import cpu_types_pkg::*;

  // Register File Related
  word_t rdat1_in, rdat2_in, next_pc_in, imm_in, instr_in;

  word_t rdat1_out, rdat2_out, next_pc_out, imm_out, instr_out;

  // Instruction Related
  logic [4:0] rd_in, rs1_in, rs2_in;

  logic [4:0] rd_out, rs1_out, rs2_out;

  // Control Unit Related
  logic Jump_in, Jalr_in, Branch_in, ALUSrcB_in, MemToReg_in, PcToReg_in, RegWrite_in, MemRead_in, MemWrite_in;
  aluop_t ALUOp_in;
  logic [3:0] FlagSel_in;
  logic [1:0] ALUSrcA_in;

  logic Jump_out, Jalr_out, Branch_out, ALUSrcB_out, MemToReg_out, PcToReg_out, RegWrite_out, MemRead_out, MemWrite_out;
  aluop_t ALUOp_out;
  logic [3:0] FlagSel_out;
  logic [1:0] ALUSrcA_out;

  // alu file ports
  modport idex (
    input   instr_in, next_pc_in,
    output  instr_out, next_pc_out
  );
  // alu file tb
  modport tb (
    input   instr_out, next_pc_out,
    output  instr_in, next_pc_in
  );
endinterface

`endif
