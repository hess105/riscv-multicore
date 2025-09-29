/*
  Immediate Generation Interface
*/

`ifndef IMMGEN_VH
`define IMMGEN_VH

`include "cpu_types_pkg.vh"

interface immgen_if;

  import cpu_types_pkg::*;

  // Input
  word_t instr;

  // Outputs
  word_t immediate;

  // file ports
  modport imgenif (
    input instr,
    output immediate
  );
  // huif file tb
  modport tb (
    output instr,
    input immediate
  );
endinterface

`endif
