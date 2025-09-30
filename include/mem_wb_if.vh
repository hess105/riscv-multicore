/*
  MEM-WB Register Interface
*/

`ifndef MEM_WB_VH
`define MEM_WB_VH

`include "cpu_types_pkg.vh"

interface mem_wb_if;

  import cpu_types_pkg::*;

  // Write Enable and Flush
  logic enable, flush;

  logic halt_in, halt_out;

  // From EXME Register
  word_t pc_in, pc_out;
  word_t ALUOut_in, ALUOut_out;
  word_t instr_in, instr_out;

  logic [4:0] rd_in, rd_out;

  logic RegWrite_in, RegWrite_out;
  logic MemToReg_in, MemToReg_out;
  logic PcToReg_in, PcToReg_out;

  // From Datapath
  word_t dmem_in, dmem_out;

  // mewb file ports
  modport mewb (
    input  enable, flush, halt_in, pc_in, ALUOut_in, dmem_in, rd_in,
           RegWrite_in, MemToReg_in, PcToReg_in, instr_in,
    output halt_out, pc_out, ALUOut_out, dmem_out, rd_out,
           RegWrite_out, MemToReg_out, PcToReg_out, instr_out
  );

  // mewb file tb
  modport tb (
    output enable, flush, halt_in, pc_in, ALUOut_in, dmem_in, rd_in,
           RegWrite_in, MemToReg_in, PcToReg_in, instr_in,
    input  halt_out, pc_out, ALUOut_out, dmem_out, rd_out,
           RegWrite_out, MemToReg_out, PcToReg_out, instr_out
  );
endinterface

`endif
