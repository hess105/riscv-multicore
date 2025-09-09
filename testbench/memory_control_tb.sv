// mapped needs this
`include "cache_control_if.vh"
`include "caches_if.vh"
`include "cpu_types_pkg.vh"
`include "cpu_ram_if.vh"
`include "./source/ram.sv"
`include "system_if.vh"

// mapped timing needs this. 1ns is too fast
`timescale 1 ns / 1 ns

typedef enum logic [2:0] {
    INIT,
    LOAD_DATA,
    STORE_DATA,
    DUMP_MEM,
    LOAD_INSTR
} test_type;

module memory_control_tb;

    import cpu_types_pkg::*;

    parameter PERIOD = 10;

    test_type LorW;

    logic CLK = 0, nRST;

    // clock
    always #(PERIOD/2) CLK++;

    // interfac

        // NEED TO INSTANTIATE
    // 2 caches
    caches_if cif0();
    caches_if cif1();
    // 1 cache control interface (passes 2 caches through it)
    cache_control_if ccif(cif0, cif1);
    // 1 ram interface
    cpu_ram_if ramif();
    // 1 ram module

    // 1 memory controller
    // ...
    // 1 system interface? yes (for memory dump purposes [system_tb.sv])
        // system.sv and singlecycle.sv
    system_if syif();

    logic halt;

    // DUT
    `ifndef MAPPED
    memory_control DUT(.CLK(CLK), .nRST(nRST), .ccif(ccif));
    ram RAM(.CLK(CLK), .nRST(nRST), .halt(halt), .ramif(ramif));
    `else
    // none??
    `endif

    // Connect ram and ccif
    assign ramif.ramaddr  = ccif.ramaddr;
    assign ramif.ramstore = ccif.ramstore;
    assign ramif.ramREN   = ccif.ramREN;
    assign ramif.ramWEN   = ccif.ramWEN;
    assign ccif.ramload   = ramif.ramload;
    assign ccif.ramstate  = ramif.ramstate;

    // Supporting Tasks

    // 1. nRST
    task automatic reset(); 
    begin

        cif0.iREN   = 1'b1;
        cif0.dREN   = 1'b0;
        cif0.dWEN   = 1'b0;
        cif0.iaddr  = '0;
        cif0.daddr  = '0;
        cif0.dstore = '0;
        cif0.ccwrite= 1'b0;
        cif0.cctrans= 1'b0;
        nRST = 1'b0;
        LorW = INIT;

        @(posedge CLK);
        @(posedge CLK);
        @(posedge CLK);

        nRST = 1'b1;

        @(posedge CLK);

    end
    endtask

    // 2. Store WORD
    task automatic store_word(input word_t addr, input word_t data);
    begin
        LorW = STORE_DATA;
        cif0.daddr = addr;
        cif0.dstore = data;
        cif0.dWEN = 1'b1;

        // Await for data to be stored
        do begin
            @(posedge CLK);
        end while (ccif.dwait == 1'b1);
        @(negedge CLK);
        cif0.dWEN = 1'b0;

    end
    endtask

    // 3. Load WORD
    task automatic load_word(input word_t addr, output word_t data, input test_type test);
    begin
        LorW = test;
        //@(negedge CLK);
        cif0.daddr = addr;
        cif0.dREN = 1'b1;
        
        // Wait for data to be loaded
        do begin
            @(posedge CLK);
        end while (ccif.dwait == 1'b1);

        data = cif0.dload;
        @(negedge CLK);
        cif0.dREN = 1'b0;
    end
    endtask

    // 4. Dump Memory
      task automatic dump_memory();
    string filename = "memcpu.hex";
    int memfd;

    LorW = DUMP_MEM;

    //syif.tbCTRL = 1;
    //syif.addr = 0;
    //syif.WEN = 0;
    //syif.REN = 0;

    memfd = $fopen(filename,"w");
    if (memfd)
      $display("Starting memory dump.");
    else
      begin $display("Failed to open %s.",filename); $finish; end

    for (int unsigned i = 0; memfd && i < 16384; i++)
    begin
      int chksum = 0;
      bit [7:0][7:0] values;
      string ihex;
      word_t w;

      //syif.addr = i << 2;
      //syif.REN = 1;
      //repeat (4) @(posedge CLK);
      //if (syif.load === 0)
      //  continue;

      // Get data to write to the end
      load_word(word_t'(i << 2), w, DUMP_MEM);

      // SKIP STORING EMPTY VALUES
      if (w == '0) begin
        continue;
      end

      values = {8'h04,16'(i),8'h00,w};
      foreach (values[j])
        chksum += values[j];
      chksum = 16'h100 - chksum;
      ihex = $sformatf(":04%h00%h%h",16'(i),w,8'(chksum));
      $fdisplay(memfd,"%s",ihex.toupper());
    end //for
    if (memfd)
    begin
      //syif.tbCTRL = 0;
      //syif.REN = 0;
      $fdisplay(memfd,":00000001FF");
      $fclose(memfd);
      $display("Finished memory dump.");
    end
  endtask

  task automatic run_pc(
    input word_t pc,
    output word_t instr
  );

  begin

    LorW = LOAD_INSTR;

    $display("\n[INSTR] @ %h", pc);

    cif0.iaddr = pc;
    cif0.iREN = 1'b1;

    do begin
        @(posedge CLK);
    end while (ccif.iwait == 1'b1);
    @(negedge CLK);
    instr = cif0.iload;

  end

  endtask


    // MAIN LOOP

    word_t data_out;
    word_t instr;
    initial begin
        
        // Defaults
        cif0.iREN    = 1'b0;
        cif0.dREN    = 1'b0;
        cif0.dWEN    = 1'b0;
        cif0.iaddr   = '0;
        cif0.daddr   = '0;
        cif0.dstore  = '0;
        cif0.ccwrite = 1'b0;
        cif0.cctrans = 1'b0;

        reset();

        // run some PC lines
        run_pc('h4, instr);
        run_pc('h8, instr);
        run_pc('hC, instr);

        //store_word(input word_t addr, input word_t data);
        store_word(32'h0000_FFFC, 'hDEAD_BEEF);
        store_word(32'h0000_FFF8, 'hBEEF_DEAD);

        //load_word(input word_t addr, output word_t data);
        load_word(32'h0000_FFFC, data_out, LOAD_DATA);
        $display("Val @ 0000_FFFC -> %h", data_out);
        load_word(32'h0000_FFF8, data_out, LOAD_DATA);
        $display("Val @ 0000_FFF8 -> %h", data_out);

        run_pc('h10, instr);
        store_word(32'h0000_FFF4, instr);

        dump_memory();

        $finish;
    end


endmodule
