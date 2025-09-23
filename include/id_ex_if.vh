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

  // ##############
  // INPUTS
  // ##############

  // Generic
  word_t pc_in, instr_in, imm_in, rdat1_in, rdat2_in, next_pc_in;

  logic [4:0] rd_in, rs1_in, rs2_in;

  // CTRL Signals
  logic RegWrite_in, MemToReg_in, MemRead_in, MemWrite_in, PcToReg_in, Jump_in, Jalr_in, Branch_in;
  logic enable, flush;

  logic [3:0] ALUOp_in;
  logic [3:0] FlagSel_in;

  logic [1:0] ALUSrcA_in;
  logic ALUSrcB_in;

  // ################
  // OUTPUTS
  // ################

  word_t pc_out, instr_out, imm_out, rdat1_out, rdat2_out, next_pc_out;

  logic [4:0] rd_out, rs1_out, rs2_out;

  // CTRL Signals
  logic RegWrite_out, MemToReg_out, MemRead_out, MemWrite_out, PcToReg_out, Jump_out, Jalr_out, Branch_out;

  logic [3:0] ALUOp_out;
  logic [3:0] FlagSel_out;

  logic [1:0] ALUSrcA_out;
  logic ALUSrcB_out;

  // idex file ports
  modport idex (
    input   pc_in, instr_in, imm_in, rd_in, rs1_in, rs2_in, RegWrite_in, next_pc_in,
            MemToReg_in, MemRead_in, MemWrite_in, PcToReg_in, Jump_in, Jalr_in, 
            Branch_in, ALUOp_in, FlagSel_in, ALUSrcA_in, ALUSrcB_in, rdat2_in, rdat1_in,
            enable, flush,

    output  pc_out, instr_out, imm_out, rd_out, rs1_out, rs2_out, RegWrite_out, next_pc_out,
            MemToReg_out, MemRead_out, MemWrite_out, PcToReg_out, Jump_out, Jalr_out, 
            Branch_out, ALUOp_out, FlagSel_out, ALUSrcA_out, ALUSrcB_out, rdat2_out, rdat1_out
  );
  // idex file tb
  modport tb (
    output  pc_in, instr_in, imm_in, rd_in, rs1_in, rs2_in, RegWrite_in, next_pc_in,
            MemToReg_in, MemRead_in, MemWrite_in, PcToReg_in, Jump_in, Jalr_in, 
            Branch_in, ALUOp_in, FlagSel_in, ALUSrcA_in, ALUSrcB_in, rdat2_in, rdat1_in,
            enable, flush,

    input   pc_out, instr_out, imm_out, rd_out, rs1_out, rs2_out, RegWrite_out, next_pc_out,
            MemToReg_out, MemRead_out, MemWrite_out, PcToReg_out, Jump_out, Jalr_out, 
            Branch_out, ALUOp_out, FlagSel_out, ALUSrcA_out, ALUSrcB_out,  rdat2_out, rdat1_out
  );
endinterface

`endif
