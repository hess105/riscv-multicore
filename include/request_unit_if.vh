`ifndef REQUEST_UNIT_IF
`define REQUEST_UNIT_IF

`include "cpu_types_pkg.vh"

interface request_unit_if;

    import cpu_types_pkg::*;

    // dhit = dReady
    // ihit = IReady
    logic dWEN, dREN, dhit, ihit, MemRead, MemWrite;

    // MemToReg & MemWrite from Textbook Figure 4.25

    // Main
    modport ru (
        input dhit, ihit, MemRead, MemWrite,
        output dWEN, dREN
    );

    // TestBench
    modport tb (
        input dWEN, dREN,
        output dhit, ihit, MemRead, MemWrite
    );

endinterface

`endif