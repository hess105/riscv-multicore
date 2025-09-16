`ifndef CONTROL_UNIT_IF
`define CONTROL_UNIT_IF

`include "cpu_types_pkg.vh"

interface control_unit_if;

  import cpu_types_pkg::*;

  // Inputs
  logic [31:0] instr;

  // outputs
  logic Jump; 
  logic Jalr; 
  logic Branch;
  logic [3:0] FlagSel;
  logic [3:0] ALUOp;
  logic [1:0] ALUSrcA;
  logic ALUSrcB;
  logic [2:0] ImmSel;
  logic PcToReg;
  logic MemToReg;
  logic RegWrite;
  logic MemRead;
  logic MemWrite;
  logic halt;

  // modports
  modport cu (
    input  instr,
    output Jump, Jalr, Branch, FlagSel,
           ALUOp, ALUSrcA, ALUSrcB, ImmSel,
           PcToReg, MemToReg, RegWrite, MemRead, MemWrite,
           halt
  );

  modport tb (
    input  Jump, Jalr, Branch, FlagSel,
           ALUOp, ALUSrcA, ALUSrcB, ImmSel,
           PcToReg, MemToReg, RegWrite, MemRead, MemWrite,
           halt,
    output instr
  );

endinterface

`endif
