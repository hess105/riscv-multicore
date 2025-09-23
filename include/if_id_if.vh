/*
  IF/ID Register Interface
*/

`ifndef IF_ID_VH
`define IF_ID_VH

// all types
`include "cpu_types_pkg.vh"

interface if_id_if;
  // import types
  import cpu_types_pkg::*;

  word_t instr_in, instr_out, pc_in, pc_out, next_pc_in, next_pc_out;
  logic enable, flush;

  // ifid file ports
  modport ifid (
    input   instr_in, pc_in, next_pc_in, enable, flush,
    output  instr_out, pc_out, next_pc_out
  );
  // alu file tb
  modport tb (
    input   instr_out, pc_out, next_pc_out, enable, flush,
    output  instr_in, pc_in, next_pc_in
  );
endinterface

`endif
