/*
  Execution to Memory Register Interface
*/

`ifndef EX_MEM_VH
`define EX_MEM_VH

`include "cpu_types_pkg.vh"

interface ex_mem_if;

  import cpu_types_pkg::*;

  // Write Enable and Flushing
  logic enable, flush;

  logic halt_in, halt_out;

  // From IDEX Register
  word_t pc_in, pc_out;
  word_t rdat2_in, rdat2_out;
  word_t instr_in, instr_out;
  
  logic [4:0] rd_in, rd_out;

  logic RegWrite_in, RegWrite_out;
  logic MemToReg_in, MemToReg_out;
  logic MemRead_in, MemRead_out;
  logic MemWrite_in, MemWrite_out;
  logic PcToReg_in, PcToReg_out;
  logic Datomic_in, Datomic_out;

  // From ALU
  word_t ALUOut_in, ALUOut_out;

  // For Jump Decisions
  logic Jump_in, Jump_out;
  logic Jalr_in, Jalr_out;
  logic Branch_in, Branch_out;
  logic Branch_Taken_in, Branch_Taken_out;

  word_t br_target_in, br_target_out;
  word_t jal_target_in, jal_target_out;
  word_t jalr_target_in, jalr_target_out;

  // exme file ports
  modport exme (
    input  enable, flush, halt_in, pc_in, rdat2_in, instr_in, rd_in,
           RegWrite_in, MemToReg_in, MemRead_in, MemWrite_in, PcToReg_in, Datomic_in,
           ALUOut_in, Jump_in, Jalr_in, Branch_in, Branch_Taken_in,
           br_target_in, jal_target_in, jalr_target_in,
    output halt_out, pc_out, rdat2_out, instr_out, rd_out,
           RegWrite_out, MemToReg_out, MemRead_out, MemWrite_out, PcToReg_out, Datomic_out,
           ALUOut_out, Jump_out, Jalr_out, Branch_out, Branch_Taken_out,
           br_target_out, jal_target_out, jalr_target_out
  );

  // alu file tb
  modport tb (
    output enable, flush, halt_in, pc_in, rdat2_in, instr_in, rd_in,
           RegWrite_in, MemToReg_in, MemRead_in, MemWrite_in, PcToReg_in, Datomic_in,
           ALUOut_in, Jump_in, Jalr_in, Branch_in, Branch_Taken_in,
           br_target_in, jal_target_in, jalr_target_in,
    input  halt_out, pc_out, rdat2_out, instr_out, rd_out,
           RegWrite_out, MemToReg_out, MemRead_out, MemWrite_out, PcToReg_out, Datomic_out,
           ALUOut_out, Jump_out, Jalr_out, Branch_out, Branch_Taken_out,
           br_target_out, jal_target_out, jalr_target_out
  );

endinterface

`endif