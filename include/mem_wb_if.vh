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
  word_t pc_in, aluout_in, dmem_in;

  logic [4:0] rd_in;

  logic RegWrite_in, MemToReg_in, PcToReg_in;

  // ##############
  // OUTPUTS
  // ##############
  word_t pc_out, aluout_out, dmem_out;

  logic [4:0] rd_out;

  logic RegWrite_out, MemToReg_out, PcToReg_out;

  // exme file ports
  modport mewb (
    input   
    output  
  );
  // alu file tb
  modport tb (

  );
endinterface

`endif
