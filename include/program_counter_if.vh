/*
  Program Counter Interface
*/

`ifndef PROGRAM_COUNTER_VH
`define PROGRAM_COUNTER_VH

`include "cpu_types_pkg.vh"

interface program_counter_if;

  import cpu_types_pkg::*;

  // Input
  word_t next_pc;
  logic pcEN;
  word_t PC_INIT;

  // Outputs
  word_t pc;

  // huif file ports
  modport pcif (
    input next_pc, pcEN, PC_INIT,
    output pc
  );
  // huif file tb
  modport tb (
    output next_pc, pcEN, PC_INIT,
    input pc
  );
endinterface

`endif
