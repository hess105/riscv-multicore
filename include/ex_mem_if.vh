/*
  EX-MEM Register Interface
*/

`ifndef EX_MEM_VH
`define EX_MEM_VH

// all types
`include "cpu_types_pkg.vh"

interface ex_mem_if;
  // import types
  import cpu_types_pkg::*;

  // ##############
  // INPUTS
  // ##############

  word_t pc_in, ALUOut_in, rdat2_in, instr_in;

  logic [4:0] rd_in;

  logic RegWrite_in, MemToReg_in, MemRead_in, MemWrite_in, PcToReg_in;
  logic enable, flush;

  // ##############
  // OUTPUTS
  // ##############

  word_t pc_out, ALUOut_out, rdat2_out, instr_out;

  logic [4:0] rd_out;

  logic RegWrite_out, MemToReg_out, MemRead_out, MemWrite_out, PcToReg_out;

  // exme file ports
  modport exme (
    input   pc_in, instr_in, ALUOut_in, rdat2_in, rd_in, RegWrite_in, MemToReg_in, MemRead_in, MemWrite_in, PcToReg_in, enable, flush,
    output  pc_out, instr_out, ALUOut_out, rdat2_out, rd_out, RegWrite_out, MemToReg_out, MemRead_out, MemWrite_out, PcToReg_out
  );
  // alu file tb
  modport tb (
    output  pc_in, instr_in, ALUOut_in, rdat2_in, rd_in, RegWrite_in, MemToReg_in, MemRead_in, MemWrite_in, PcToReg_in, enable, flush,
    input   pc_out, instr_out, ALUOut_out, rdat2_out, rd_out, RegWrite_out, MemToReg_out, MemRead_out, MemWrite_out, PcToReg_out 
  );
endinterface

`endif
