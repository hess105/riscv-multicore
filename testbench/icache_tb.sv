`include "caches_if.vh"
`include "datapath_cache_if.vh"
`include "cpu_types_pkg.vh"

`timescale 1 ns / 1 ns

module icache_tb;

  parameter PERIOD = 10;
  logic CLK = 0, nRST;
  always #(PERIOD/2) CLK = ~CLK;

  // Interfaces
  caches_if cif();
  datapath_cache_if dcif();

  // DUT
  icache DUT(CLK, nRST, dcif, cif);

  logic [25:0] TAG;
  logic [3:0] INDEX;
  logic [1:0] BYTE;

  initial begin
    // Defaults
    nRST = 0;
    dcif.halt = 0;
    dcif.imemREN = 0;
    dcif.imemaddr = '0;
    cif.iwait = '0;
    cif.iload = '0;
    

    // nRST
    @(posedge CLK);
    nRST = 1;
    @(posedge CLK);

    // #######################
    // Test 1: Miss then Fill
    // #######################
    TAG = 26'h0001234;
    INDEX = 4'h0;
    BYTE = 2'b00;

    dcif.imemREN = 1'b1;
    dcif.imemaddr = {TAG, INDEX, BYTE};
    @(posedge CLK);

    cif.iwait = 1'b1;
    @(posedge CLK);

    cif.iwait = 1'b0;
    cif.iload = 32'hDEADBEEF;
    @(posedge CLK);

    cif.iload = '0;
    @(posedge CLK);

    dcif.imemaddr = 32'h0000_0100;
    @(posedge CLK);

    $display("Test 1: ihit=%0b imemload=0x%h", dcif.ihit, dcif.imemload);

    // #####################################
    // Test 2: Miss then Fill (new address)
    // #####################################
    TAG = 26'h0004444;
    INDEX = 4'h1;
    BYTE = 2'b00;

    dcif.imemREN = 1'b1;
    dcif.imemaddr = {TAG, INDEX, BYTE};
    @(posedge CLK);

    cif.iwait = 1'b1;
    @(posedge CLK);

    cif.iwait = 1'b0;
    cif.iload = 32'hA1B2_C3D4;
    @(posedge CLK);

    cif.iload = '0;
    @(posedge CLK);

    dcif.imemaddr = 32'h0000_0200;
    @(posedge CLK);

    $display("Test 1: ihit=%0b imemload=0x%h", dcif.ihit, dcif.imemload);

    // Finish
    dcif.halt = 1; 
    repeat (10) @(posedge CLK);
    $finish;
  end

endmodule