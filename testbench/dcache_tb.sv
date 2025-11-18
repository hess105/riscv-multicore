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
  logic ihit0;
  logic ihit1;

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
    TEST_FLUSH,
    TEST_CC_LD0,
    TEST_CC_LD1,
    TEST_CC_SW0,
    TEST_CC_SW1
  } test_id_t;

  typedef enum logic [1:0] {
    TEST_SINGLE,
    TEST_COHERENCE
  } test_type_t;

  test_id_t test_id;
  test_type_t test_type;

  // ---------------
  // Interfaces
  // ---------------
  caches_if cif0();
  caches_if cif1();
  cache_control_if ccif (
    .cif0(cif0),
    .cif1(cif1)
  );

  datapath_cache_if dcif0();
  datapath_cache_if dcif1();

  cpu_ram_if ramif();

  // Ram debug signals
  logic [13:0] dbg_addr;
  logic [31:0] dbg_data_out;
  logic dhit0, dhit1;

  // Dcache instnatations
  dcache DCACHE0(
    .CLK(CLK),
    .nRST(nRST),
    .dcif(dcif0),
    .cif(cif0.dcache),
    .ihit(ihit0),
    .dhit(dhit0)
  );
  dcache DCACHE1(
    .CLK(CLK),
    .nRST(nRST),
    .dcif(dcif1),
    .cif(cif1.dcache),
    .ihit(ihit1),
    .dhit(dhit1)
  );

  logic halt = dcif0.halt || dcif1.halt;

  memory_control MEM_CTRL(
    .CLK(CLK),
    .nRST(nRST),
    .ccif(ccif.cc),
    .dhit({dhit1,dhit0})
  );
  ram RAM(
    .CLK(CLK),
    .nRST(nRST),
    .halt(halt),
    .ramif(ramif.ram),
    .dbg_addr(dbg_addr),
    .dbg_data_out(dbg_data_out)
  );

  always_comb begin
    // connect RAM <-> cache_control_if
    ramif.ramREN = ccif.ramREN;
    ramif.ramWEN = ccif.ramWEN;
    ramif.ramaddr = ccif.ramaddr;
    ramif.ramstore = ccif.ramstore;

    ccif.ramload = ramif.ramload;
    ccif.ramstate = ramif.ramstate;

    // simple ihit model: I-cache hits whenever core is not halted
    ihit0 = ~dcif0.halt;
    ihit1 = ~dcif1.halt;
  end

  initial begin

    logic [31:0] ram_data;

    // Defaults
    nRST = 1'b0;
    test_id = TEST_IDLE;
    test_type = TEST_SINGLE;
    dcif0.halt = 0;
    dcif0.imemREN = 0;
    dcif0.dmemREN = 0;
    dcif0.dmemWEN = 0;
    dcif0.datomic = 0;
    dcif0.dmemstore = '0;
    dcif0.dmemaddr = '0;
    dcif0.imemaddr = '0;

    // keep second core idle during single-cache tests
    dcif1.halt = 0;
    dcif1.imemREN = 0;
    dcif1.dmemREN = 0;
    dcif1.dmemWEN = 0;
    dcif1.datomic = 0;
    dcif1.dmemstore = '0;
    dcif1.dmemaddr = '0;
    dcif1.imemaddr = '0;

    dbg_addr = '0;

    // nRST
    #(PERIOD*1);
    @(posedge CLK);
    nRST = 1;
    #(PERIOD*1);

    // #####################################
    // Single Cache Testing
    test_type = TEST_SINGLE;
    // #####################################

    // load something into the cache (way 0)
    test_id = TEST_WAY0_LOAD;
    dcif0.dmemaddr = 32'h00000000;
    dcif0.dmemstore = 32'h1111_1111; // TEST_WAY0_LOAD
    dcif0.dmemREN = 1'b1;
    dcif0.dmemWEN = 1'b0;
    dcif0.halt = 1'b0;

    wait (DCACHE0.state == DCACHE0.ALL0); // wait until transaction started
    wait (DCACHE0.state == DCACHE0.COMPARE); // wait until transaction is finished
    dcif0.dmemREN = 1'b0;

    // load something into the other way
    test_id = TEST_WAY1_LOAD;
    dcif0.dmemaddr = 32'hffff0000;
    dcif0.dmemstore = 32'h2222_2222; // TEST_WAY1_LOAD
    dcif0.dmemREN = 1'b1;
    dcif0.dmemWEN = 1'b0;
    dcif0.halt = 1'b0;

    wait (DCACHE0.state == DCACHE0.ALL0); 
    wait (DCACHE0.state == DCACHE0.COMPARE);
    dcif0.dmemREN = 1'b0;

    // read next index from RAM
    test_id = TEST_READ_NEW_INDEX;
    dcif0.dmemaddr = 32'b00000000000000000000000000_001_0_00;
    dcif0.dmemstore = 32'h3333_3333; // TEST_READ_NEW_INDEX
    dcif0.dmemREN = 1'b1;
    dcif0.dmemWEN = 1'b0;
    dcif0.halt = 1'b0;

    wait (DCACHE0.state == DCACHE0.ALL0); 
    wait (DCACHE0.state == DCACHE0.COMPARE);
    dcif0.dmemREN = 1'b0;

    // write to data already in cache
    test_id = TEST_WRITE_HIT;
    dcif0.dmemaddr = 32'b00000000000000000000000000_001_0_00;
    dcif0.dmemstore = 32'h4444_4444; // TEST_WRITE_HIT
    dcif0.dmemREN = 1'b0;
    dcif0.dmemWEN = 1'b1;
    dcif0.halt = 1'b0;

    wait (dcif0.dhit == 1'b1);
    @(posedge CLK);
    @(posedge CLK);
    dcif0.dmemWEN = 1'b0;

    // consecutive read hits
    test_id = TEST_CONSEC_READS;
    dcif0.dmemaddr = 32'b00000000000000000000000000_001_0_00;
    dcif0.dmemstore = 32'h4444_4444; // same data as WRITE_HIT
    dcif0.dmemREN = 1'b1;
    dcif0.dmemWEN = 1'b0;
    dcif0.halt = 1'b0;

    wait (dcif0.dhit == 1'b1);
    @(posedge CLK);
    @(posedge CLK);
    dcif0.dmemREN = 1'b0;

    // write to data not in cache
    test_id = TEST_WRITE_MISS;
    dcif0.dmemaddr = 32'b00000000000000000000000000_010_0_00;
    dcif0.dmemstore = 32'h6666_6666; // TEST_WRITE_MISS
    dcif0.dmemREN = 1'b0;
    dcif0.dmemWEN = 1'b1;
    dcif0.halt = 1'b0;

    wait (DCACHE0.state == DCACHE0.ALL0); 
    wait (DCACHE0.state == DCACHE0.COMPARE);
    dcif0.dmemWEN = 1'b0;

    // datapath read hit way0
    test_id = TEST_DATAPATH_HIT0;
    dcif0.dmemaddr = 32'b00000000000000000000000000_000_0_00;
    dcif0.dmemstore = 32'h7777_7777; // TEST_DATAPATH_HIT0
    dcif0.dmemREN = 1'b1;
    dcif0.dmemWEN = 1'b0;
    dcif0.halt = 1'b0;

    wait (dcif0.dhit == 1'b1);
    @(posedge CLK);
    @(posedge CLK);
    dcif0.dmemREN = 1'b0;

    // datapath read hit way1
    test_id = TEST_DATAPATH_HIT1;
    dcif0.dmemaddr = 32'hffff0000;
    dcif0.dmemstore = 32'h8888_8888; // TEST_DATAPATH_HIT1
    dcif0.dmemREN = 1'b1;
    dcif0.dmemWEN = 1'b0;
    dcif0.halt = 1'b0;

    wait (dcif0.dhit == 1'b1);
    @(posedge CLK);
    @(posedge CLK);
    dcif0.dmemREN = 1'b0;

    // eviction on read clean
    test_id = TEST_EVICT_READ;
    dcif0.dmemaddr = 32'b10101010101000000000000000_000_0_00; // should replace way0, index0
    dcif0.dmemstore = 32'h9999_9999; // TEST_EVICT_READ
    dcif0.dmemREN = 1'b1;
    dcif0.dmemWEN = 1'b0;
    dcif0.halt = 1'b0;

    wait (DCACHE0.state == DCACHE0.ALL0); 
    wait (DCACHE0.state == DCACHE0.COMPARE);
    dcif0.dmemREN = 1'b0;

    // eviction on write clean
    test_id = TEST_EVICT_WRITE;
    dcif0.dmemaddr = 32'b01010101010100000000000000_000_0_00; // should replace way1, index0
    dcif0.dmemstore = 32'hAAAA_AAAA; // TEST_EVICT_WRITE
    dcif0.dmemREN = 1'b0;
    dcif0.dmemWEN = 1'b1;
    dcif0.halt = 1'b0;

    wait (DCACHE0.state == DCACHE0.ALL0); 
    wait (DCACHE0.state == DCACHE0.COMPARE);
    dcif0.dmemWEN = 1'b0;

    // write another
    test_id = TEST_WRITE_ANOTHER;
    dcif0.dmemREN = 1'b0;
    dcif0.dmemaddr = 32'b00001111000000000000000000_010_0_00;
    dcif0.dmemstore = 32'hBBBB_BBBB; // TEST_WRITE_ANOTHER
    dcif0.dmemREN = 1'b0;
    dcif0.dmemWEN = 1'b1;
    dcif0.halt = 1'b0;

    wait (DCACHE0.state == DCACHE0.ALL0); 
    wait (DCACHE0.state == DCACHE0.COMPARE);
    dcif0.dmemWEN = 1'b0;

    // write back
    test_id = TEST_WRITEBACK_ANOTHER;
    dcif0.dmemREN = 1'b0;
    dcif0.dmemaddr = 32'b00001010000000000000000000_010_0_00;
    dcif0.dmemstore = 32'hCCCC_CCCC; // TEST_WRITE_ANOTHER
    dcif0.dmemREN = 1'b0;
    dcif0.dmemWEN = 1'b1;
    dcif0.halt = 1'b0;

    wait (DCACHE0.state == DCACHE0.WB0); 
    wait (DCACHE0.state == DCACHE0.COMPARE);
    dcif0.dmemWEN = 1'b0;

    // flush
    test_id = TEST_FLUSH;
    dcif0.dmemREN = 1'b0;
    dcif0.dmemaddr = 32'b00001111110000000000000000_100_0_00;
    dcif0.dmemstore = 32'hFFFF_FFFF; // TEST_FLUSH
    dcif0.dmemREN = 1'b0;
    dcif0.dmemWEN = 1'b0;
    dcif0.halt = 1'b1;

    wait (DCACHE0.state == DCACHE0.HITCNT); 

    @(posedge CLK);
    @(posedge CLK);

    // #####################################
    // Reset System for Multicore Testing
    // #####################################

    // Defaults
    nRST = 1'b0;
    test_id = TEST_IDLE;
    test_type = TEST_COHERENCE;
    dcif0.halt = 0;
    dcif0.imemREN = 0;
    dcif0.dmemREN = 0;
    dcif0.dmemWEN = 0;
    dcif0.datomic = 0;
    dcif0.dmemstore = '0;
    dcif0.dmemaddr = '0;
    dcif0.imemaddr = '0;

    dcif1.halt = 0;
    dcif1.imemREN = 0;
    dcif1.dmemREN = 0;
    dcif1.dmemWEN = 0;
    dcif1.datomic = 0;
    dcif1.dmemstore = '0;
    dcif1.dmemaddr = '0;
    dcif1.imemaddr = '0;
    dbg_addr = '0;

    // nRST
    #(PERIOD*1);
    @(posedge CLK);
    nRST = 1;
    #(PERIOD*1);

    // #####################################
    // Coherence Cache Testing
    // #####################################
    test_id = TEST_IDLE;

    // Test 1:
    // Both cores read the same line putting into shared state
    // Core 0 will write an invalidate the data in Core1

    test_id = TEST_CC_LD0;
    dcif0.dmemaddr = 32'h0000_0000;
    dcif0.dmemstore = 32'hAAAA_AAAA;
    dcif0.dmemREN   = 1'b1;
    dcif0.dmemWEN   = 1'b0;
    dcif0.halt      = 1'b0;

    // wait for fill to complete on core0
    wait (DCACHE0.state == DCACHE0.ALL0);
    wait (DCACHE0.state == DCACHE0.COMPARE);
    dcif0.dmemREN   = 1'b0;

    // Core1 reads same addr A
    test_id = TEST_CC_LD1;
    dcif1.dmemaddr = 32'h0000_0000;
    dcif1.dmemstore = 32'hAAAA_AAAA;
    dcif1.dmemREN   = 1'b1;
    dcif1.dmemWEN   = 1'b0;
    dcif1.halt      = 1'b0;

    // This should exercise ARBITRATE -> SNOOP -> RAM_LW* path
    // and end with a read hit for core1
    wait (dcif1.dhit == 1'b1);
    @(posedge CLK);
    dcif1.dmemREN   = 1'b0;

    @(posedge CLK); // settle

    // CORE0 will now write to this location while both are holding it
    test_id = TEST_CC_SW0;
    dcif0.dmemaddr = 32'h0000_0000;
    dcif0.dmemstore = 32'hDEAD_BEEF;
    dcif0.dmemREN = 1'b0;
    dcif0.dmemWEN = 1'b1;
    dcif0.halt = 1'b0;

    wait (dcif0.dhit == 1'b1);
    @(posedge CLK);
    dcif0.dmemWEN = 1'b0;

    // CORE1 will now read this location again and we see what should happen
    test_id = TEST_CC_LD1;
    dcif1.dmemaddr = 32'h0000_0000;
    dcif1.dmemstore = 32'hAAAA_AAAA;
    dcif1.dmemREN   = 1'b1;
    dcif1.dmemWEN   = 1'b0;
    dcif1.halt      = 1'b0;

    wait (DCACHE1.state == DCACHE1.ALL0);
    wait (DCACHE1.state == DCACHE1.COMPARE);
    dcif1.dmemREN   = 1'b0;

    @(posedge CLK);

    
    $finish;
  end

endmodule
