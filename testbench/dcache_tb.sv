`define USE_VIVADO

`include "caches_if.vh"
`include "datapath_cache_if.vh"
`include "cpu_ram_if.vh"
`include "cache_control_if.vh"
`include "cpu_types_pkg.vh"

`timescale 1 ns / 1 ns

module dcache_tb;

  parameter PERIOD = 10;
  logic CLK = 1'b0;
  logic nRST = 1'b1;
  logic ihit;

  always #(PERIOD/2) CLK = ~CLK;

  // --------------------------------
  // Test Enumaration for Waveforms
  // --------------------------------

  typedef enum logic [4:0] {
    TEST_IDLE,
    TEST_WAY0_LOAD,
    TEST_WAY1_LOAD,
    TEST_READ_NEW_INDEX,
    TEST_WRITE_HIT,
    TEST_CONSEC_READS,
    TEST_WRITE_MISS,
    TEST_DATAPATH_HIT0,
    TEST_DATAPATH_HIT1,
    TEST_EVICT_READ,
    TEST_EVICT_WRITE,
    TEST_WRITE_ANOTHER,
    TEST_WRITEBACK_ANOTHER,
    TEST_FLUSH
  } test_id_t;

  test_id_t test_id;

  // ---------------
  // Interfaces
  // ---------------
  caches_if cif0();
  caches_if cif1();
  cache_control_if ccif (
    .cif0(cif0),
    .cif1(cif1)
  );

  datapath_cache_if dcif();

  cpu_ram_if ramif();

  // Ram debug signals
  logic [13:0] dbg_addr;
  logic [31:0] dbg_data_out;

  // DUT
  dcache DUT(CLK, nRST, dcif, cif0.dcache, ihit);
  memory_control MEM_CTRL(CLK, nRST, ccif.cc);
  ram RAM(CLK, nRST, dcif.halt, ramif.ram, dbg_addr, dbg_data_out);

  always_comb begin
    ramif.ramREN = ccif.ramREN;
    ramif.ramWEN = ccif.ramWEN;
    ramif.ramaddr = ccif.ramaddr;
    ramif.ramstore = ccif.ramstore;

    ccif.ramload = ramif.ramload;
    ccif.ramstate = ramif.ramstate;

    cif1.iREN = 1'b0;
    cif1.dREN = 1'b0;
    cif1.dWEN = 1'b0;
    cif1.dstore = '0;
    cif1.iaddr = '0;
    cif1.daddr = '0;
    cif1.ccwrite = 1'b0;
    cif1.cctrans = 1'b0;

    ihit = ~dcif.halt;
  end

  initial begin

    logic [31:0] ram_data;

    // Defaults
    nRST = 1'b0;
    test_id = TEST_IDLE;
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
    #(PERIOD*1);
    @(posedge CLK);
    nRST = 1;
    #(PERIOD*1);

    // load something into the cache (way 0)
    test_id = TEST_WAY0_LOAD;
    dcif.dmemaddr = 32'h00000000;
    dcif.dmemstore = 32'h1111_1111; // TEST_WAY0_LOAD
    dcif.dmemREN = 1'b1;
    dcif.dmemWEN = 1'b0;
    dcif.halt = 1'b0;

    wait (DUT.state == DUT.ALL0); // wait until transaction started
    wait (DUT.state == DUT.COMPARE); // wait until transaction is finished
    dcif.dmemREN = 1'b0;

    // load something into the other way
    test_id = TEST_WAY1_LOAD;
    dcif.dmemaddr = 32'hffff0000;
    dcif.dmemstore = 32'h2222_2222; // TEST_WAY1_LOAD
    dcif.dmemREN = 1'b1;
    dcif.dmemWEN = 1'b0;
    dcif.halt = 1'b0;

    wait (DUT.state == DUT.ALL0); 
    wait (DUT.state == DUT.COMPARE);
    dcif.dmemREN = 1'b0;

    // read next index from RAM
    test_id = TEST_READ_NEW_INDEX;
    dcif.dmemaddr = 32'b00000000000000000000000000_001_0_00;
    dcif.dmemstore = 32'h3333_3333; // TEST_READ_NEW_INDEX
    dcif.dmemREN = 1'b1;
    dcif.dmemWEN = 1'b0;
    dcif.halt = 1'b0;

    wait (DUT.state == DUT.ALL0); 
    wait (DUT.state == DUT.COMPARE);
    dcif.dmemREN = 1'b0;

    // write to data already in cache
    test_id = TEST_WRITE_HIT;
    dcif.dmemaddr = 32'b00000000000000000000000000_001_0_00;
    dcif.dmemstore = 32'h4444_4444; // TEST_WRITE_HIT
    dcif.dmemREN = 1'b0;
    dcif.dmemWEN = 1'b1;
    dcif.halt = 1'b0;

    wait (dcif.dhit == 1'b1);
    @(posedge CLK);
    dcif.dmemWEN = 1'b0;

    // consecutive read hits
    test_id = TEST_CONSEC_READS;
    dcif.dmemaddr = 32'b00000000000000000000000000_001_0_00;
    dcif.dmemstore = 32'h4444_4444; // same data as WRITE_HIT
    dcif.dmemREN = 1'b1;
    dcif.dmemWEN = 1'b0;
    dcif.halt = 1'b0;

    wait (dcif.dhit == 1'b1);
    @(posedge CLK);
    dcif.dmemREN = 1'b0;

    // write to data not in cache
    test_id = TEST_WRITE_MISS;
    dcif.dmemaddr = 32'b00000000000000000000000000_010_0_00;
    dcif.dmemstore = 32'h6666_6666; // TEST_WRITE_MISS
    dcif.dmemREN = 1'b0;
    dcif.dmemWEN = 1'b1;
    dcif.halt = 1'b0;

    wait (DUT.state == DUT.ALL0); 
    wait (DUT.state == DUT.COMPARE);
    dcif.dmemWEN = 1'b0;

    // datapath read hit way0
    test_id = TEST_DATAPATH_HIT0;
    dcif.dmemaddr = 32'b00000000000000000000000000_000_0_00;
    dcif.dmemstore = 32'h7777_7777; // TEST_DATAPATH_HIT0
    dcif.dmemREN = 1'b1;
    dcif.dmemWEN = 1'b0;
    dcif.halt = 1'b0;

    wait (dcif.dhit == 1'b1);
    @(posedge CLK);
    dcif.dmemREN = 1'b0;

    // datapath read hit way1
    test_id = TEST_DATAPATH_HIT1;
    dcif.dmemaddr = 32'hffff0000;
    dcif.dmemstore = 32'h8888_8888; // TEST_DATAPATH_HIT1
    dcif.dmemREN = 1'b1;
    dcif.dmemWEN = 1'b0;
    dcif.halt = 1'b0;

    wait (dcif.dhit == 1'b1);
    @(posedge CLK);
    dcif.dmemREN = 1'b0;

    // eviction on read clean
    test_id = TEST_EVICT_READ;
    dcif.dmemaddr = 32'b10101010101000000000000000_000_0_00; // should replace way0, index0
    dcif.dmemstore = 32'h9999_9999; // TEST_EVICT_READ
    dcif.dmemREN = 1'b1;
    dcif.dmemWEN = 1'b0;
    dcif.halt = 1'b0;

    wait (DUT.state == DUT.ALL0); 
    wait (DUT.state == DUT.COMPARE);
    dcif.dmemREN = 1'b0;

    // eviction on write clean
    test_id = TEST_EVICT_WRITE;
    dcif.dmemaddr = 32'b01010101010100000000000000_000_0_00; // should replace way1, index0
    dcif.dmemstore = 32'hAAAA_AAAA; // TEST_EVICT_WRITE
    dcif.dmemREN = 1'b0;
    dcif.dmemWEN = 1'b1;
    dcif.halt = 1'b0;

    wait (DUT.state == DUT.ALL0); 
    wait (DUT.state == DUT.COMPARE);
    dcif.dmemWEN = 1'b0;

    // write another
    test_id = TEST_WRITE_ANOTHER;
    dcif.dmemREN = 1'b0;
    dcif.dmemaddr = 32'b00001111000000000000000000_010_0_00;
    dcif.dmemstore = 32'hBBBB_BBBB; // TEST_WRITE_ANOTHER
    dcif.dmemREN = 1'b0;
    dcif.dmemWEN = 1'b1;
    dcif.halt = 1'b0;

    wait (DUT.state == DUT.ALL0); 
    wait (DUT.state == DUT.COMPARE);
    dcif.dmemWEN = 1'b0;

    // write back
    test_id = TEST_WRITEBACK_ANOTHER;
    dcif.dmemREN = 1'b0;
    dcif.dmemaddr = 32'b00001010000000000000000000_010_0_00;
    dcif.dmemstore = 32'hCCCC_CCCC; // TEST_WRITE_ANOTHER
    dcif.dmemREN = 1'b0;
    dcif.dmemWEN = 1'b1;
    dcif.halt = 1'b0;

    wait (DUT.state == DUT.WB0); 
    wait (DUT.state == DUT.COMPARE);
    dcif.dmemWEN = 1'b0;

    // flush
    test_id = TEST_FLUSH;
    dcif.dmemREN = 1'b0;
    dcif.dmemaddr = 32'b00001111110000000000000000_100_0_00;
    dcif.dmemstore = 32'hFFFF_FFFF; // TEST_FLUSH
    dcif.dmemREN = 1'b0;
    dcif.dmemWEN = 1'b0;
    dcif.halt = 1'b1;

    wait (DUT.state == DUT.HITCNT); 

    @(posedge CLK);
    test_id = TEST_IDLE;
    @(posedge CLK);
    
    $finish;
  end


endmodule
