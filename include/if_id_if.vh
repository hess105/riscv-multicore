/*
  Instruction Fetch / Instruction Decode Register
*/

`ifndef IF_ID_VH
`define IF_ID_VH

`include "cpu_types_pkg.vh"

interface if_id_if;

  import cpu_types_pkg::*;

  // Write Enable and Flush control
  logic enable, flush;

  // Main Logic
  word_t instr_in, instr_out;
  word_t pc_in, pc_out;

  // ifid file ports
  modport ifid (
    input   instr_in, pc_in, enable, flush,
    output  instr_out, pc_out
  );
  // alu file tb
  modport tb (
    input   instr_out, pc_out, enable, flush,
    output  instr_in, pc_in
  );
endinterface

`endif
