/*
  alu file interface
*/

`ifndef ALU_FILE_IF_VH
`define ALU_FILE_IF_VH

// all types
`include "cpu_types_pkg.vh"

interface alu_file_if;
  // import types
  import cpu_types_pkg::*;

  logic     is_zero, is_neg, is_overflow;
  logic [3:0] aluop;
  word_t    a, b, out;

  // alu file ports
  modport af (
    input   a, b, aluop,
    output  is_neg, is_zero, is_overflow, out
  );
  // alu file tb
  modport tb (
    input   is_neg, is_zero, is_overflow, out,
    output  a, b, aluop
  );
endinterface

`endif
