`define USE_VIVADO

`include "caches_if.vh"
`include "datapath_cache_if.vh"
`include "cpu_ram_if.vh"
`include "cache_control_if.vh"
`include "cpu_types_pkg.vh"

`timescale 1 ns / 1 ns

module dcache_tb;

  parameter PERIOD = 10;
  logic CLK = 0, nRST;
  always #(PERIOD/2) CLK = ~CLK;

  // Memory array (4096 Words)
  // logic [31:0] mem [4095:0];
  // assign mem[31:0] = '0;

  // Interfaces
  caches_if cif();
  caches_if cif1();
  datapath_cache_if dcif();
  cpu_ram_if ramif();
  cache_control_if ccif (
    .cif0(cif),
    .cif1(cif1)
  );

  logic [13:0] dbg_addr;
  logic [31:0] dbg_data_out;

  // DUT
  dcache DUT(CLK, nRST, dcif, cif.dcache);
  memory_control MEM_CTRL(CLK, nRST, ccif.cc);
  ram RAM(CLK, nRST, dcif.halt, ramif.ram, dbg_addr, dbg_data_out);


  always_comb begin
    ramif.ramREN = ccif.ramREN;
    ramif.ramWEN = ccif.ramWEN;
    ramif.ramaddr = ccif.ramaddr;
    ramif.ramstore = ccif.ramstore;

    ccif.ramload  = ramif.ramload;
    ccif.ramstate = ramif.ramstate;

    cif1.iREN = 1'b0;
    cif1.dREN = 1'b0;
    cif1.dWEN = 1'b0;
    cif1.dstore = '0;
    cif1.iaddr = '0;
    cif1.daddr = '0;
    cif1.ccwrite = 1'b0;
    cif1.cctrans = 1'b0;
  end

  task write_ram_direct(input logic[31:0] addr, input logic[31:0] data);
      @(posedge CLK);
      $display("[%0t ns] TB_DIRECT: Writing RAM Addr 0x%h = 0x%h", $time, addr, data);
      // Use force if direct write ports are not available:
      force RAM.mem[addr >> 2] = data;
      @(posedge CLK); // Allow one cycle for write
      release RAM.mem[addr >> 2];
      // If ram.sv had debug write ports:
      // ram_direct_addr <= addr;
      // ram_direct_store <= data;
      // ram_direct_wen <= 1;
      // wait (ramif.ramstate == ACCESS); // Wait for RAM to accept write
      // @(posedge CLK);
      // ram_direct_wen <= 0;
  endtask

  task read_ram_direct(input logic[31:0] addr, output logic[31:0] data);
    @(posedge CLK);
    dbg_addr <= addr >> 2;
    @(posedge CLK); @(posedge CLK); // Wait 2 cycles for BRAM read latency
    data = dbg_data_out;
    $display("[%0t ns] TB_DIRECT: Read RAM Addr 0x%h = 0x%h", $time, addr, data);
  endtask

  // Write Task
  task write_word(input logic[31:0] addr, input logic[31:0] data);
    @(posedge CLK);
    dcif.dmemaddr <= addr;
    dcif.dmemstore <= data;
    dcif.dmemWEN <= 1;
    $display("[%t] Write Task: Request Write to address 0x%h with data 0x%h", $time, addr, data);

    wait(dcif.dhit);
    // repeat (5) @(posedge CLK);
    @(posedge CLK);

    dcif.dmemWEN <= 0;
    $display("[%t] Write Task: Write to address 0x%h was complete. dhit was %b", $time, addr, dcif.dhit);
  endtask

  // Read 
  task read_word(input logic[31:0] addr, input logic[31:0] expected_data);
    @(posedge CLK);
    dcif.dmemaddr <= addr;
    dcif.dmemREN <= 1;
    $display("[%t] Read Task: Request Read from address 0x%h", $time, addr);

    wait(dcif.dhit);

    if (expected_data == dcif.dmemload) begin
      $display("[%t] Read Task: Read from address 0x%h with correct data 0x%h", $time, addr, dcif.dmemload);
    end else begin
      $display("[%t] Read Task: Read from address 0x%h but with wrong data 0x%h (expected: 0x%h).", $time, addr, dcif.dmemload, expected_data);
    end
    @(posedge CLK);

    dcif.dmemREN <= 0;
  endtask



  initial begin

    logic [31:0] ram_data;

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
    dbg_addr = '0;

    // nRST
    @(posedge CLK);
    nRST = 1;
    @(posedge CLK);

    $display("Pre-loading RAM");
    write_ram_direct(32'h0000_0000, 32'h0000000A); // mem[0]  = A
    write_ram_direct(32'h0000_0004, 32'h000000B); // mem[1]  = B (part of block A)
    write_ram_direct(32'h0000_0020, 32'h000000C); // mem[8]  = C
    write_ram_direct(32'h0000_0024, 32'h000000D); // mem[9]  = D (part of block C)
    write_ram_direct(32'h0000_0040, 32'h000000E); // mem[16] = E
    write_ram_direct(32'h0000_0044, 32'h000000F); // mem[17] = F (part of block E)
    write_ram_direct(32'h0000_0060, 32'h0000001); // mem[24] = 1
    write_ram_direct(32'h0000_0064, 32'h0000002); // mem[25] = 2 (part of block 1)

    write_ram_direct(32'h0000_0008, 32'h11110000); // mem[2]
    write_ram_direct(32'h0000_000C, 32'h1111FFFF); // mem[3]
    write_ram_direct(32'h0000_0028, 32'h22220000); // mem[10]
    write_ram_direct(32'h0000_002C, 32'h2222FFFF); // mem[11]
    write_ram_direct(32'h0000_0048, 32'h33330000); // mem[18]
    write_ram_direct(32'h0000_004C, 32'h3333FFFF); // mem[19]
    @(posedge CLK);
    $display("RAM Pre-load complete. Starting tests");

    // Test 1
    // write to uninitialized address and then read
    // $display("Test 1");
    // read_word(32'h0000_0000, 32'h00500293); //miss, load block (mem[0:1]) into way0[0]
    // write_word(32'h0000_0000, 32'hAAAAAAAA); 
    // read_word(32'h0000_0004, 32'h00010337); //hit
    // read_word(32'h0000_0000, 32'hAAAAAAAA);
    // // read_word(32'h0000_1000, 32'h0);
    // // read_word(32'h0000_1004, 32'h0);

    $display("\n[1] Testing Read-Miss, Spatial Hit, Write-Hit");
    read_word(32'h0000_0000, 32'h0000000A); // Read-miss, loads block A/B
    read_word(32'h0000_0004, 32'h0000000B); // Read-hit (spatial)
    write_word(32'h0000_0000, 32'hAAAAAAAA); // Write-hit, makes block A/B dirty
    read_word(32'h0000_0000, 32'hAAAAAAAA); // Read-hit (dirty data)
    read_word(32'h0000_0004, 32'h0000000B); // Read-hit (unchanged word)

    // // Test 2
    // $display("Test 2: Write-Back on Dirty Eviction");
    // write_word(32'h0000_0008, 32'h1111_1111); // way 0 index 1
    // write_word(32'h0000_2008, 32'h2222_2222); // way 1 index 1
    // write_word(32'h0000_5008, 32'hBBBB_BBBB);
    // // write_word(32'h0000_4008, 32'hCCCC_CCCC);
    // read_word(32'h0000_4008, 32'h0);
    // // $display("Triggering dirty eviction. Expect a WRITE to memory from the cache.");
    // // read_word(32'h0000_6008, 32'h0); // miss evicts dirty way 0
    // repeat(5) @(posedge CLK);

    $display("\n[2] Testing Write-Back on Dirty Eviction");
    read_word(32'h0000_0020, 32'h0000000C); // Read-miss, loads block C/D into way 1. Way 0 is now LRU.
    read_word(32'h0000_0024, 32'h0000000D); // Read-hit spatial.
    // This next read MUST evict the dirty block A/B from Way 0.
    // Expect a write-back of AAAAAAAA to Addr 0x0 and 0000000B to Addr 0x4
    $display("[2b] Triggering dirty eviction of block A/B. Expect write-back");
    read_word(32'h0000_0040, 32'h0000000E); // Read-miss, loads block E/F into way 0.
    repeat(5) @(posedge CLK); // Allow time for WB

    // // Test 3
    // $display("Test 3: Testing LRU Policy");
    // write_word(32'h0000_0010, 32'hCCCCCCCC); // access index 2 way 0
    // write_word(32'h0000_2010, 32'hDDDD_DDDD); // access index 2 way 1
    // read_word(32'h0000_0010, 32'hCCCCCCCC);  // access way 0 again. Way 1 is now LRU.
    // $display("Triggering eviction of LRU block (way 1)");
    // write_word(32'h0000_4010, 32'hEEEE_EEEE); // miss -> replace way 1
    // read_word(32'h0000_0010, 32'hCCCCCCCC);  // hit

    $display("\n[3] Testing LRU Policy");
    // Cache has block C/D (way 1) and E/F (way 0). Way 1 (C/D) is LRU.
    read_word(32'h0000_0044, 32'h0000000F); // Read-hit spatial on E/F (way 0). Way 1 is still LRU.
    // This next read should evict the LRU block (C/D in way 1). It's clean, so no WB.
    $display("[3b] Triggering eviction of LRU block C/D (clean)");
    read_word(32'h0000_0060, 32'h00000001); // Read-miss, loads block 1/2 into way 1.
    // Block E/F should still be present in Way 0.
    read_word(32'h0000_0040, 32'h0000000E); // Read-hit.


    // // Test 4
    // $display("Test 4: Testing Halt and Flush");
    // write_word(32'h0000_0018, 32'hFACE_B00C); // index 3 dirty
    // write_word(32'h0000_0024, 32'hDEAD_BEEF); // index 4 dirty
    // @(posedge CLK);
    // dcif.halt = 1;
    // $display("Asserting HALT. Cache should start flushing.");
    // wait(dcif.flushed);
    // $display("Flush complete.");

    $display("\n[4] Testing Halt and Flush");
    // Make multiple blocks dirty
    write_word(32'h0000_0008, 32'hFACEB00C); // Index 1, dirty
    write_word(32'h0000_002C, 32'hDEADBEEF); // Index 1, different block, dirty
    write_word(32'h0000_0040, 32'hBEEFFACE); // Index 0, dirty (overwrites E/F)

    // if (mem[32'h0018 >> 2] == 32'hFACE_B00C) $display("SUCCESS: Dirty data at 0x0018 was flushed correctly.");
    // else $display("FAILURE: Dirty data at 0x0018 was NOT flushed. Mem has 0x%h", mem[32'h0018 >> 2]);

    // if (mem[32'h0024 >> 2] == 32'hDEAD_BEEF) $display("SUCCESS: Dirty data at 0x0024 was flushed correctly.");
    // else $display("FAILURE: Dirty data at 0x0024 was NOT flushed. Mem has 0x%h", mem[32'h0024 >> 2]);

    // if (mem[32'h3100 >> 2] != 32'hDEADBEEF) $display("SUCCESS: Hit counter was written to address 0x3100. Value: %d", mem[32'h3100 >> 2]);
    // else $display("FAILURE: Hit counter was NOT written to address 0x3100.");


    // Finish
    // dcif.halt = 1; 

    @(posedge CLK);
    dcif.halt = 1;
    $display("[%0t ns] TB_CPU: Asserting HALT.", $time);
    wait(dcif.flushed);
    $display("[%0t ns] TB_CPU: Detected dcif.flushed signal.", $time);

    // Verify RAM using debug port
    read_ram_direct(32'h0000_0008, ram_data); // Check addr 0x8
    if (ram_data == 32'hFACEB00C) $display("SUCCESS: Flush Addr 0x08 correct.");
    else $display("FAILURE: Flush Addr 0x08 WRONG. RAM has 0x%h", ram_data);

    read_ram_direct(32'h0000_002C, ram_data); // Check addr 0x2C
    if (ram_data == 32'hDEADBEEF) $display("SUCCESS: Flush Addr 0x2C correct.");
    else $display("FAILURE: Flush Addr 0x2C WRONG. RAM has 0x%h", ram_data);
    
    read_ram_direct(32'h0000_0040, ram_data); // Check addr 0x40
    if (ram_data == 32'hBEEFFACE) $display("SUCCESS: Flush Addr 0x40 correct.");
    else $display("FAILURE: Flush Addr 0x40 WRONG. RAM has 0x%h", ram_data);

    // Check hit counter
    read_ram_direct(32'h3100, ram_data);
    if (ram_data != '0 && ram_data !== 'X) $display("SUCCESS: Hit counter written. Value: %d", ram_data);
    else $display("FAILURE: Hit counter NOT written.");

    repeat (10) @(posedge CLK);
    $finish;
  end

endmodule
