/*
  Forwarding Unit Interface
*/

`ifndef FORWARD_UNIT_VH
`define FORWARD_UNIT_VH

`include "cpu_types_pkg.vh"

interface forward_unit_if;

  import cpu_types_pkg::*;

  // IDEX Pipeline Inputs 
  regbits_t rs1_ex, rs2_ex;


  // EXME Pipeline Inputs 
  regbits_t rd_mem;
  logic RegWrite_Mem;

  // MEWB Pipeline Inputs 
  regbits_t rd_wb;
  logic RegWrite_wb;

  // Output Signals
  // ALU Muxes Control Ports
  logic [1:0] ForwardA, ForwardB;

  // fuif file ports
  modport fu (
    input   rs1_ex, rs2_ex, rd_mem, rd_wb, RegWrite_Mem, RegWrite_wb,
    output  ForwardA, ForwardB
  );
  // alu file tb
  modport tb (
    output   rs1_ex, rs2_ex, rd_mem, rd_wb, RegWrite_Mem, RegWrite_wb,
    input  ForwardA, ForwardB
  );
endinterface

`endif
