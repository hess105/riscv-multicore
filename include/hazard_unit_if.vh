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

  // Flushing / Jump Logic
  logic Jump;
  logic Jalr;
  logic Branch;
  logic branch_taken;

  // Outputs
  logic NOP;
  logic ifidWEN;
  logic PCWrite;

  logic jumping;
  logic [1:0] next_pc_mux;

  // DEFINE NEXT_PC MUX AS FOLLOWS
  // 2'b00 = pc + 4
  // 2'b01 = br_target
  // 2'b10 = jal_target
  // 2'b11 = jalr_target

  // huif file ports
  modport huif (
    input   rd, instr, MemRead, Jump, Jalr, Branch, branch_taken,
    output  NOP, ifidWEN, PCWrite, jumping, next_pc_mux
  );
  // huif file tb
  modport tb (
    output   rd, instr, MemRead, Jump, Jalr, Branch, branch_taken,
    input  NOP, ifidWEN, PCWrite, jumping, next_pc_mux
  );
endinterface

`endif
