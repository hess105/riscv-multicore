`ifndef CONTROL_UNIT_IF
`define CONTROL_UNIT_IF

`include "cpu_types_pkg.vh"

interface control_unit_if;

    import cpu_types_pkg::*;

    // Input
    logic [31:0] instr;

    // Conditionals
    logic Jump;
    logic Branch;
    logic [2:0] FlagSel;
    logic Jalr;
    logic [3:0] ALUOp;
    logic [1:0] ALUSrcA;
    logic ALUSrcB;
    logic MemToReg;
    logic RegWrite;
    logic MemRead;
    logic MemWrite;

    // I KNOW THERE IS MORE FOR CONDITIONAL STATEMENTS

    // Main
    modport cu (
        input instr,
        output Jump, Branch, FlagSel, Jalr, ALUOp, ALUSrcA, ALUSrcB, MemToReg, RegWrite, MemRead, MemWrite
    );

    // Test Bench
    modport tb (
        input Jump, Branch, FlagSel, Jalr, ALUOp, ALUSrcA, ALUSrcB, MemToReg, RegWrite, MemRead, MemWrite,
        output instr
    );


endinterface


`endif