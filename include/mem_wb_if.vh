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

  // From EXME Register
  word_t pc_in, pc_out;
  word_t ALUOut_in, ALUOut_out;

  logic [4:0] rd_in, rd_out;

  logic RegWrite_in, RegWrite_out;
  logic MemToReg_in, MemToReg_out;
  logic PcToReg_in, PcToReg_out;

  // From Datapath
  word_t dmem_in, dmem_out;

  // mewb file ports
  modport mewb (
    input  enable, flush, pc_in, ALUOut_in, dmem_in, rd_in,
           RegWrite_in, MemToReg_in, PcToReg_in,
    output pc_out, ALUOut_out, dmem_out, rd_out,
           RegWrite_out, MemToReg_out, PcToReg_out
  );

  // mewb file tb
  modport tb (
    output enable, flush, pc_in, ALUOut_in, dmem_in, rd_in,
           RegWrite_in, MemToReg_in, PcToReg_in,
    input  pc_out, ALUOut_out, dmem_out, rd_out,
           RegWrite_out, MemToReg_out, PcToReg_out
  );
endinterface

`endif
