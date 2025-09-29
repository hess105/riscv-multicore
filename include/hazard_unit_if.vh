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
  logic ifidWEN;
  logic PCWrite;

  // huif file ports
  modport huif (
    input   rd, instr, MemRead,
    output  NOP, ifidWEN, PCWrite
  );
  // huif file tb
  modport tb (
    output   rd, instr, MemRead,
    input  NOP, ifidWEN, PCWrite
  );
endinterface

`endif
