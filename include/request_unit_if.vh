`ifndef REQUEST_UNIT_IF
`define REQUEST_UNIT_IF

`include "cpu_types_pkg.vh"

interface request_unit_if;

    import cpu_types_pkg::*;

    // dhit = dReady
    // ihit = IReady
    logic dWEN, dREN, dhit, ihit, dmemREN, dmemWEN;

    // MemToReg & MemWrite from Textbook Figure 4.25

    // Main
    modport ru (
        input dhit, ihit, dWEN, dREN, 
        output dmemREN, dmemWEN
    );

    // TestBench
    modport tb (
        input dhit, ihit, dmemREN, dmemWEN,
        output dWEN, dREN
    );

endinterface

`endif