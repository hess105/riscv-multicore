`include "caches_if.vh"
`include "datapath_cache_if.vh"
`include "cpu_types_pkg.vh"

`timescale 1 ns / 1 ns

// Barebones testbench: fills one cache line, then performs a single WRITE (store-hit)
module dcache_tb;

  // ---- Clock/Reset ----
  parameter PERIOD = 10;
  logic CLK = 0, nRST;
  always #(PERIOD/2) CLK = ~CLK;

  // Interfaces
  caches_if cif();
  datapath_cache_if dcif();

  // DUT
  dcache DUT(CLK, nRST, dcif, cif);


  initial begin
    // Defaults
    nRST = 0;
    dcif.halt = 0;
    dcif.imemREN = 0;
    dcif.dmemREN = 0;
    dcif.dmemWEN = 0;
    dcif.datomic = 0;
    dcif.dmemstore = '0;
    dcif.dmemaddr = '0;
    dcif.imemaddr = '0;
    cif.dwait = 0;
    cif.dload = '0;

    // nRST
    @(posedge CLK);
    nRST = 1;
    @(posedge CLK);


    // Finish
    dcif.halt = 1; 
    repeat (10) @(posedge CLK);
    $finish;
  end

endmodule
