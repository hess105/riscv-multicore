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

    $display("Test 2: ihit=%0b imemload=0x%h", dcif.ihit, dcif.imemload);

    // ######################
    // Test 3: Conflict Miss
    // ######################
    TAG = 26'h000AAAA;
    INDEX = 4'h2;
    BYTE = 2'b00;
    dcif.imemREN  = 1'b1;
    dcif.imemaddr = {TAG, INDEX, BYTE};
    @(posedge CLK);

    cif.iwait = 1'b1; 
    @(posedge CLK);
    
    cif.iwait = 1'b0; 
    cif.iload = 32'hAAAA_AAAA; 
    @(posedge CLK);
    
    cif.iload = '0; 
    @(posedge CLK);

    dcif.imemaddr = {TAG, INDEX, BYTE}; 
    @(posedge CLK);

    $display("Test 3:After A fill: ihit=%0b (expect 1)  load=0x%08h", dcif.ihit, dcif.imemload);

    TAG = 26'h000BBBB; 
    INDEX = 4'h2; 
    BYTE = 2'b00;
    dcif.imemaddr = {TAG, INDEX, BYTE}; 
    @(posedge CLK);
    cif.iwait = 1'b1; 
    @(posedge CLK);
    cif.iwait = 1'b0; 
    cif.iload = 32'hBBBB_BBBB; 
    @(posedge CLK);
    cif.iload = '0; 
    @(posedge CLK);

    dcif.imemaddr = {26'h000AAAA, 4'h2, 2'b00}; 
    @(posedge CLK);

    $display("Test 3: A after B: ihit=%0b (expect 0)", dcif.ihit);

    dcif.imemaddr = {26'h000BBBB, 4'h2, 2'b00}; 
    @(posedge CLK);

    $display("Test 3: B: ihit=%0b (expect 1)  load=0x%08h", dcif.ihit, dcif.imemload);

    // ##########################
    // Test 4: Reset during WAIT
    // ##########################

    TAG = 26'h000C0DE; 
    INDEX = 4'h7; 
    BYTE = 2'b00;
    dcif.imemREN  = 1'b1;
    dcif.imemaddr = {TAG, INDEX, BYTE};
    @(posedge CLK);

    // Start memory wait
    cif.iwait = 1'b1;
    @(posedge CLK);

    // Assert reset mid-wait (active low)
    nRST = 0; 
    @(posedge CLK); 
    @(posedge CLK);

    nRST = 1; 
    @(posedge CLK);

    // After reset, should miss (line invalidated)
    cif.iwait = 1'b0; 
    cif.iload = '0;
    dcif.imemaddr = {TAG, INDEX, BYTE}; 
    @(posedge CLK);
    $display("Test 4: After reset: ihit=%0b (expect 0)", dcif.ihit);

    // Re-fill and check hit
    cif.iwait = 1'b1; 
    @(posedge CLK);

    cif.iwait = 1'b0; 
    cif.iload = 32'hC0DE_C0DE; 
    @(posedge CLK);

    cif.iload = '0; 
    @(posedge CLK);

    dcif.imemaddr = {TAG, INDEX, BYTE}; 
    @(posedge CLK);

    $display("Test 4: After re-fill: ihit=%0b (expect 1)  load=0x%08h", dcif.ihit, dcif.imemload);

    // ############################
    // Test 5: Long Memory Latency
    // ############################
    TAG = 26'h000DEDE; 
    INDEX = 4'h9; 
    BYTE = 2'b00;
    dcif.imemREN  = 1'b1;
    dcif.imemaddr = {TAG, INDEX, BYTE}; 
    @(posedge CLK);

    cif.iwait = 1'b1; 
    @(posedge CLK); 
    @(posedge CLK); 
    @(posedge CLK); 
    @(posedge CLK); 
    @(posedge CLK);

    cif.iwait = 1'b0; 
    cif.iload = 32'hFAAF_AFFA; 
    @(posedge CLK);

    cif.iload = '0; 
    @(posedge CLK);

    // Should now hit
    dcif.imemaddr = {TAG, INDEX, BYTE}; 
    @(posedge CLK);
    $display("Test 5: Long wait fill: ihit=%0b (expect 1)  load=0x%08h", dcif.ihit, dcif.imemload);

    // ###############################
    // Test 6: Fill all Line of Cache
    // ###############################
    for (int i = 0; i < 16; i++) begin
      TAG   = 26'h0010000 + i;
      INDEX = i[3:0];
      BYTE  = 2'b00;

      dcif.imemREN  = 1'b1;
      dcif.imemaddr = {TAG, INDEX, BYTE}; 
      @(posedge CLK);

      cif.iwait = 1'b1; 
      @(posedge CLK);

      cif.iwait = 1'b0; 
      cif.iload = {16'hF00D, 12'(i), 4'h0}; 
      @(posedge CLK);
      cif.iload = '0; 
      @(posedge CLK);
    end

    dcif.imemaddr = {26'h0010000 + 0, 4'h0, 2'b00}; 
    @(posedge CLK);
    $display("Test 6:Line[0] ihit=%0b (expect 1) load=0x%08h", dcif.ihit, dcif.imemload);
    
    dcif.imemaddr = {26'h0010000 + 7, 4'h7, 2'b00}; 
    @(posedge CLK);
    $display("Test 6:ine[7] ihit=%0b (expect 1) load=0x%08h", dcif.ihit, dcif.imemload);
    
    dcif.imemaddr = {26'h0010000 + 15, 4'hF, 2'b00}; 
    @(posedge CLK);
    $display("Test 6:Line[15] ihit=%0b (expect 1) load=0x%08h", dcif.ihit, dcif.imemload);

    // Finish
    dcif.halt = 1; 
    repeat (10) @(posedge CLK);
    $finish;
  end

endmodule