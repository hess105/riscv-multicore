/*
  MEM-WB Register Interface
*/

`ifndef MEM_WB_VH
`define MEM_WB_VH

// all types
`include "cpu_types_pkg.vh"

interface mem_wb_if;
  // import types
  import cpu_types_pkg::*;

  // ##############
  // INPUTS
  // ##############
  word_t pc_in, ALUOut_in, dmem_in;

  logic [4:0] rd_in;

  logic RegWrite_in, MemToReg_in, PcToReg_in;
  logic enable, flush;

  // ##############
  // OUTPUTS
  // ##############
  word_t pc_out, ALUOut_out, dmem_out;

  logic [4:0] rd_out;

  logic RegWrite_out, MemToReg_out, PcToReg_out;

  // exme file ports
  modport mewb (
    input   pc_in, ALUOut_in, dmem_in, rd_in, RegWrite_in, MemToReg_in, PcToReg_in, enable, flush,
    output  pc_out, ALUOut_out, dmem_out, rd_out, RegWrite_out, MemToReg_out, PcToReg_out
  );
  // alu file tb
  modport tb (
    output  pc_in, ALUOut_in, dmem_in, rd_in, RegWrite_in, MemToReg_in, PcToReg_in, enable, flush,
    input   pc_out, ALUOut_out, dmem_out, rd_out, RegWrite_out, MemToReg_out, PcToReg_out
  );
endinterface

`endif
