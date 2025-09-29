/*
  Hazard Unit Interface
*/

`ifndef HAZARD_UNIT_VH
`define HAZARD_UNIT_VH

`include "cpu_types_pkg.vh"

interface hazard_unit_if;

  import cpu_types_pkg::*;

  // Input
  logic [4:0] rd;
  word_t instr;
  logic MemRead;

  // Outputs
  logic NOP;
  logic ifid_wen;
  logic PCWrite;

  // huif file ports
  modport huif (
    input   rd, instr, MemRead,
    output  NOP, ifid_wen, PCWrite
  );
  // huif file tb
  modport tb (
    output   rd, instr, MemRead,
    input  NOP, ifid_wen, PCWrite
  );
endinterface

`endif
