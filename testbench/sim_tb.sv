// Minimal self-contained testbench used by run_tests.py (Verilator).
// Runs meminit.mem on the dual-core system until halt, then dumps RAM.
`include "system_if.vh"
`timescale 1 ns / 1 ns

module sim_tb;
  logic CLK = 0, nRST = 1;
  logic [31:0] dbg_data;
  int unsigned cycles = 0;
  int unsigned limit = 2000000;

  always #5 CLK = ~CLK;

  system_if syif();
  system DUT (CLK, nRST, syif, 14'b0, dbg_data);

  initial begin
    syif.tbCTRL = 0;
    syif.addr = 0;
    syif.store = 0;
    syif.WEN = 0;
    syif.REN = 0;
    @(negedge CLK) nRST = 0;  // real falling edge for the async resets
    repeat (4) @(negedge CLK);
    nRST = 1;
    while (!syif.halt && cycles < limit) begin
      @(negedge CLK);
      cycles++;
    end
    // cycles counts CLK; the cores run at CLK/2
    $display("RESULT %s %0d", syif.halt ? "HALT" : "TIMEOUT", cycles / 2);
    $writememh("memdump.mem", DUT.RAM.mem);
    $finish;
  end
endmodule
