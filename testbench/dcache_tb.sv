`include "caches_if.vh"
`include "datapath_cache_if.vh"
`include "cpu_types_pkg.vh"

`timescale 1 ns / 1 ns

module dcache_tb;

  parameter PERIOD = 10;
  logic CLK = 0, nRST;
  always #(PERIOD/2) CLK = ~CLK;

  // Interfaces
  caches_if cif();
  datapath_cache_if dcif();

  // DUT
  dcache DUT(CLK, nRST, dcif, cif);

  logic [25:0] TAG;
  logic [2:0] INDEX;
  logic DBLK;
  logic [1:0] DBYT;

  // ##################
  // Memory Simulation
  // ##################

  always @(posedge CLK) begin
    if (cif.dREN || cif.dWEN ) begin
      // simulate latency
      cif.dwait <= 1;
      @(posedge CLK);
      cif.dwait <= 1;
      @(posedge CLK);
      cif.dwait <= 0;
    end
  end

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

    // Test 1
    // write to uninitialized address and then read
    $display("Test 1: Write-Miss and Read-Hit");

    //write_word(32'h0000_1000, 32'hAAAAAAAA);
    //read_word(32'h0000_1000, 32'hAAAAAAAA);
    //read_word(32'h0000_1004, 32'h0);


    // Test 2
    $display("Test 2: Write-Back on Dirty Eviction");

    // WRITE0
    TAG = 26'h0001111;
    INDEX = 4'h0;
    DBLK = 1'h0;
    DBYT = 2'h0;

    dcif.dmemWEN = 1'b1;
    dcif.dmemaddr = {TAG, INDEX, DBLK, DBYT};
    @(posedge CLK);

    cif.dwait = 1'b1;
    @(posedge CLK);

    cif.dwait = 1'b0;
    cif.dload = 32'hAAAA_AAAA;
    @(posedge CLK);

    cif.dload = '0;
    dcif.dmemWEN = '0;
    @(posedge CLK);

    // WRITE 1
    TAG = 26'h0002222;
    INDEX = 4'h0;
    DBLK = 1'h0;
    DBYT = 2'h0;

    dcif.dmemWEN = 1'b1;
    dcif.dmemaddr = {TAG, INDEX, DBLK, DBYT};
    @(posedge CLK);

    cif.dwait = 1'b1;
    @(posedge CLK);

    cif.dwait = 1'b0;
    cif.dload = 32'h1111_1111;
    @(posedge CLK);

    cif.dload = '0;
    dcif.dmemWEN = '0;
    @(posedge CLK);


    //write_word(32'h0000_0008, 32'h1111_1111); // way 0 index 1
    //write_word(32'h0000_2008, 32'h2222_2222); // way 1 index 1
    //write_word(32'h0000_0008, 32'hBBBB_BBBB);
    //read_word(32'h0000_4008, 32'h0);
    //$display("Triggering dirty eviction. Expect a WRITE to memory from the cache.");
    //read_word(32'h0000_6008, 32'h0); // miss evicts dirty way 0
    //repeat(5) @(posedge CLK);
    /*

    // Test 3
    $display("Test 3: Testing LRU Policy");
    write_word(32'h0000_0010, 32'hCCCCCCCC); // access index 2 way 0
    write_word(32'h0000_2010, 32'hDDDD_DDDD); // access index 2 way 1
    read_word(32'h0000_0010, 32'hCCCCCCCC);  // access way 0 again. Way 1 is now LRU.
    $display("Triggering eviction of LRU block (way 1)");
    write_word(32'h0000_4010, 32'hEEEE_EEEE); // miss -> replace way 1
    read_word(32'h0000_0010, 32'hCCCCCCCC);  // hit

    // Test 4
    $display("Test 4: Testing Halt and Flush");
    write_word(32'h0000_0018, 32'hFACE_B00C); // index 3 dirty
    write_word(32'h0000_0024, 32'hDEAD_BEEF); // index 4 dirty
    @(posedge CLK);
    dcif.halt = 1;
    $display("Asserting HALT. Cache should start flushing.");
    wait(dcif.flushed);
    $display("Flush complete.");

    if (mem[32'h0018 >> 2] == 32'hFACE_B00C) $display("SUCCESS: Dirty data at 0x0018 was flushed correctly.");
    else $display("FAILURE: Dirty data at 0x0018 was NOT flushed. Mem has 0x%h", mem[32'h0018 >> 2]);

    if (mem[32'h0024 >> 2] == 32'hDEAD_BEEF) $display("SUCCESS: Dirty data at 0x0024 was flushed correctly.");
    else $display("FAILURE: Dirty data at 0x0024 was NOT flushed. Mem has 0x%h", mem[32'h0024 >> 2]);

    if (mem[32'h3100 >> 2] != 32'hDEADBEEF) $display("SUCCESS: Hit counter was written to address 0x3100. Value: %d", mem[32'h3100 >> 2]);
    else $display("FAILURE: Hit counter was NOT written to address 0x3100.");

    */
    // Finish
    dcif.halt = 1; 
    repeat (10) @(posedge CLK);
    $finish;
  end

endmodule
