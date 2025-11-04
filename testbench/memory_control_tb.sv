// mapped needs this
`include "cache_control_if.vh"
`include "caches_if.vh"
`include "cpu_types_pkg.vh"
`include "cpu_ram_if.vh"
`include "./source/ram.sv"
`include "system_if.vh"

// mapped timing needs this.
`timescale 1 ns / 1 ns

typedef enum logic [2:0] {
    INIT,
    LOAD_DATA,
    STORE_DATA,
    DUMP_MEM,
    LOAD_INSTR
} test_type;
module memory_control_tb;

    // Import the package to define word_t, ACCESS, etc.
    import cpu_types_pkg::*; 

    parameter PERIOD = 10;
    test_type LorW; 

    logic CLK = 0, nRST;
    logic halt = 0; // For RAM module

    // clock
    always #(PERIOD/2) CLK++;
    // --- Interfaces ---
    caches_if cif0(); // Simulates Cache 0
    caches_if cif1(); // Simulates Cache 1
    
    // This interface bundles cif0 and cif1 and adds RAM signals
    cache_control_if ccif(cif0, cif1);
    // This is the interface for the RAM module
    cpu_ram_if ramif();
    // DUT (Your Partner's Bus Controller)
    memory_control DUT(
        .CLK(CLK), 
        .nRST(nRST), 
        .ccif(ccif) 
    );
    // RAM Model
    ram RAM(
        .CLK(CLK), 
        .nRST(nRST), 
        .halt(halt), 
        .ramif(ramif) // Correct connection
    );
    // TB Connections
    assign ramif.ramaddr  = ccif.ramaddr;
    assign ramif.ramstore = ccif.ramstore;
    assign ramif.ramREN   = ccif.ramREN;
    assign ramif.ramWEN   = ccif.ramWEN;
    assign ccif.ramload   = ramif.ramload;
    assign ccif.ramstate  = ramif.ramstate;

    // Supporting Tasks

    // nRST
    task automatic reset();
    begin
        cif0.iREN   = 1'b0; cif0.dREN   = 1'b0;
        cif0.dWEN   = 1'b0;
        cif0.iaddr  = '0;   cif0.daddr  = '0;   cif0.dstore = '0;
        cif0.ccwrite= 1'b0; cif0.cctrans= 1'b0;
        cif1.iREN   = 1'b0; cif1.dREN   = 1'b0; cif1.dWEN   = 1'b0;
        cif1.iaddr  = '0;
        cif1.daddr  = '0;   cif1.dstore = '0;
        cif1.ccwrite= 1'b0; cif1.cctrans= 1'b0;

        LorW = INIT;
        nRST = 1'b0;
        @(posedge CLK);
        @(posedge CLK); @(posedge CLK);
        nRST = 1'b1;
        @(posedge CLK);
    end
    endtask

    // 2. Store WORD (Write-Back)
    task automatic store_word(input int cache_num, input word_t addr, input word_t data);
    begin
        LorW = STORE_DATA;
        $display("[%0t] TB: Core %0d >> REQ_WRITEBACK at %h", $time, cache_num, addr);
        if (cache_num == 0) begin
            wait (cif0.ccwait == 0); // 1. Wait until peripheral is not busy
            cif0.daddr = addr;
            cif0.dstore = data; 
            cif0.dWEN = 1'b1;     // 2. Assert request
            @(posedge CLK);         // 3. Wait one cycle
            wait (cif0.ccwait == 1); // 4. Wait for DUT to acknowledge (get busy)
            cif0.dWEN = 1'b0;     // 5. De-assert request
            @(posedge CLK);         // 6. Wait one cycle
            wait (cif0.ccwait == 0); // 7. Wait for DUT to finish (not busy)
            @(posedge CLK);
            cif0.daddr = '0;
            cif0.dstore = '0;
            $display("[%0t] TB: Core 0 << WRITEBACK complete", $time);
        end else begin
            wait (cif1.ccwait == 0); // 1. Wait until peripheral is not busy
            cif1.daddr = addr;
            cif1.dstore = data;
            cif1.dWEN = 1'b1;     // 2. Assert request
            @(posedge CLK);         // 3. Wait one cycle
            wait (cif1.ccwait == 1); // 4. Wait for DUT to acknowledge (get busy)
            cif1.dWEN = 1'b0;     // 5. De-assert request
            @(posedge CLK);         // 6. Wait one cycle
            wait (cif1.ccwait == 0); // 7. Wait for DUT to finish (not busy)
            @(posedge CLK);
            cif1.daddr = '0;
            cif1.dstore = '0;
            $display("[%0t] TB: Core 1 << WRITEBACK complete", $time);
        end
    end
    endtask

    // Load WORD (Coherent Data Read)
    task automatic load_word(input int cache_num, input word_t addr, output word_t data);
    begin
        LorW = LOAD_DATA;
        $display("[%0t] TB: Core %0d >> REQ_DATA_READ (cctrans) at %h", $time, cache_num, addr);
        if (cache_num == 0) begin
            wait (cif0.dwait == 0); // 1. Wait until peripheral is not busy
            cif0.daddr = addr;
            cif0.cctrans = 1'b1; 
            cif0.dREN = 1'b1;       // 2. Assert request
            @(posedge CLK);        // 3. Wait one cycle
            wait (cif0.dwait == 1); // 4. Wait for DUT to acknowledge (get busy)
            cif0.cctrans = 1'b0;
            cif0.dREN = 1'b0;       // 5. De-assert request
            @(posedge CLK);        // 6. Wait one cycle
            wait (cif0.dwait == 0); // 7. Wait for DUT to finish (not busy)
            data = cif0.dload;
            $display("[%0t] TB: Core 0 << RECV_DATA word: %h", $time, data);
        end else begin
            wait (cif1.dwait == 0); // 1. Wait until peripheral is not busy
            cif1.daddr = addr;
            cif1.cctrans = 1'b1;
            cif1.dREN = 1'b1;       // 2. Assert request
            @(posedge CLK);        // 3. Wait one cycle
            wait (cif1.dwait == 1); // 4. Wait for DUT to acknowledge (get busy)
            cif1.cctrans = 1'b0;
            cif1.dREN = 1'b0;       // 5. De-assert request
            @(posedge CLK);        // 6. Wait one cycle
            wait (cif1.dwait == 0); // 7. Wait for DUT to finish (not busy)
            data = cif1.dload;
            $display("[%0t] TB: Core 1 << RECV_DATA word: %h", $time, data);
        end
    end
    endtask
    
    // Load INSTRUCTION
    task automatic run_pc(input int cache_num, input word_t pc, output word_t instr);
    begin
        LorW = LOAD_INSTR;
        $display("\n[%0t] TB: Core %0d >> REQ_INSTR at %h", $time, cache_num, pc);
        if (cache_num == 0) begin
            wait (cif0.iwait == 0); // 1. Wait until peripheral is not busy
            cif0.iaddr = pc;
            cif0.iREN = 1'b1;       // 2. Assert request
            @(posedge CLK);        // 3. Wait one cycle
            wait (cif0.iwait == 1); // 4. Wait for DUT to acknowledge (get busy)
            cif0.iREN = 1'b0;       // 5. De-assert request
            @(posedge CLK);        // 6. Wait one cycle
            wait (cif0.iwait == 0); // 7. Wait for DUT to finish (not busy)
            instr = cif0.iload;
            $display("[%0t] TB: Core 0 << RECV_INSTR word: %h", $time, instr);
        end else begin
            wait (cif1.iwait == 0); // 1. Wait until peripheral is not busy
            cif1.iaddr = pc;
            cif1.iREN = 1'b1;       // 2. Assert request
            @(posedge CLK);        // 3. Wait one cycle
            wait (cif1.iwait == 1); // 4. Wait for DUT to acknowledge (get busy)
            cif1.iREN = 1'b0;       // 5. De-assert request
            @(posedge CLK);        // 6. Wait one cycle
            wait (cif1.iwait == 0); // 7. Wait for DUT to finish (not busy)
            instr = cif1.iload;
            $display("[%0t] TB: Core 1 << RECV_INSTR word: %h", $time, instr);
        end
    end
    endtask

    // Dump Memory
    task automatic dump_memory();
        string filename = "memcpu.hex";
        int memfd;
        word_t w;
        int chksum = 0;
        bit [7:0][7:0] values;
        string ihex;

        LorW = DUMP_MEM;

        memfd = $fopen(filename,"w");
        if (memfd)
            $display("Starting memory dump");
        else
            begin $display("Failed to open %s.",filename); $finish;
        end

        for (int unsigned i = 0; i < 1024; i++) // Check first 1K words
        begin
            run_pc(0, word_t'(i << 2), w);
            if (w == '0) continue;

            chksum = 0;
            values = {8'h04,16'(i),8'h00,w};
            foreach (values[j])
                chksum += values[j];
            chksum = 16'h100 - chksum;
            ihex = $sformatf(":04%h00%h%h",16'(i),w,8'(chksum));
            $fdisplay(memfd,"%s",ihex.toupper());
        end //for
        
        if (memfd)
        begin
            $fdisplay(memfd,":00000001FF");
            $fclose(memfd);
            $display("Finished memory dump");
        end
    endtask
    
    // Mock Core 0's cache state (for when C1 requests)
    logic core0_is_modified = 1'b0;
    logic core0_is_shared = 1'b0;
    word_t core0_data_word = 32'hCAFEBABE; 

    always @(posedge CLK) begin
        if (cif0.ccwait && (cif0.ccsnoopaddr != '0)) begin // DUT is snooping us
            $display("[%0t] TB: Core 0 << SNOOP REQ for %h", $time, cif0.ccsnoopaddr);
            if (core0_is_modified) begin
                $display("    (Core 0 has in M state)");
                cif0.ccwrite = 1'b1; // Signal writeback
                cif0.dstore = core0_data_word; // Provide data on dstore
            end
            else if (core0_is_shared) begin
                $display("    (Core 0 has in S state, providing data)");
                cif0.ccwrite = 1'b0;
                cif0.dstore = core0_data_word; // Provide data on dstore
            end else begin
                $display("    (Core 0 has in I state)");
                cif0.ccwrite = 1'b0; 
                cif0.dstore = 32'b0; // Provide 0 data
            end
        end else if (!cif0.ccwait) begin // When not busy
            cif0.ccwrite = 1'b0; // Default: no writeback
        end
    end

    // Mock Core 1's cache state (for when C0 requests)
    logic core1_is_modified = 1'b0;
    logic core1_is_shared = 1'b0;
    word_t core1_data_word = 32'hFEEDFACE; 

    always @(posedge CLK) begin
        if (cif1.ccwait && (cif1.ccsnoopaddr != '0)) begin // DUT is snooping us
            $display("[%0t] TB: Core 1 << SNOOP REQ for %h", $time, cif1.ccsnoopaddr);
            if (core1_is_modified) begin
                $display("    (Core 1 has in M state)");
                cif1.ccwrite = 1'b1; // Signal writeback
                cif1.dstore = core1_data_word; // Provide data on dstore
            end
            else if (core1_is_shared) begin
                $display("    (Core 1 has in S state, providing data)");
                cif1.ccwrite = 1'b0;
                cif1.dstore = core1_data_word; // Provide data on dstore
            end else begin
                $display("    (Core 1 has in I state)");
                cif1.ccwrite = 1'b0;
                cif1.dstore = 32'b0; // Provide 0 data
            end
        end else if (!cif1.ccwait) begin // When not busy
            cif1.ccwrite = 1'b0; // Default: no writeback
        end
    end


    word_t data_out;
    word_t instr_out;
    
    initial begin
        $display("Starting memory_control_tb (Lab 10)");
        
        reset();
        // Initialize RAM using store_word task
        $display("Initializing RAM");
        core1_is_modified = 1'b0;
        core1_is_shared = 1'b0;
        store_word(0, 32'h0000_0100, 32'hAAAA_AAAA);
        store_word(0, 32'h0000_0104, 32'hBBBB_BBBB);
        store_word(0, 32'h0000_0200, 32'hDEAD_BEEF);
        store_word(0, 32'h0000_0800, 32'h0101_0101);
        
        // Test 1: Core 0 Instruction Read (Non-coherent)
        // Tests IDLE -> INSTRUCTION -> IDLE
        run_pc(0, 32'h0000_0100, instr_out);
        #50;

        // Test 2: Core 1 Data Read (Snoop Miss / "I" state)
        // Tests IDLE -> ARBITRATE -> SNOOP -> RAM_LW0 -> RAM_LW1 -> IDLE
        $display("Test 2: C1 Read, C0 is 'I'");
        core0_is_modified = 1'b0;
        core0_is_shared = 1'b0;
        load_word(1, 32'h0000_0200, data_out);
        #100;

        // Test 3: Core 0 Data Read (Snoop Hit / "S" state)
        $display("Test 3: C0 Read, C1 is 'S'");
        core1_is_modified = 1'b0;
        core1_is_shared = 1'b1; 
        load_word(0, 32'h0000_0200, data_out);
        #100;

        // Test 4: Core 1 Data Read (Snoop Hit / "M" state)
        // Tests IDLE -> ARBITRATE -> SNOOP -> CACHE_LW0 -> CACHE_LW1 -> IDLE
        $display("Test 4: C1 Read, C0 is 'M'");
        core0_is_modified = 1'b1; 
        core0_is_shared = 1'b0;
        core0_data_word = 32'hCAFEBABE; 
        load_word(1, 32'h0000_0400, data_out); 
        #100;

        // Test 5: Core 0 Write-Back
        // Tests IDLE -> WB0 -> WB1 -> IDLE
        $display("Test 5: C0 Write-Back");
        store_word(0, 32'h0000_0800, 32'h1234_5678); 
        #100;

        // Test 6: Arbitration (cctrans > iREN)
        // Tests IDLE priority: cctrans[1] should be serviced before iREN[0]
        $display("Test 6: Arbitration C0(iREN) vs C1(cctrans)");
        core0_is_modified = 1'b0; core0_is_shared = 1'b0; 
        fork
            begin #10; run_pc(0, 32'h0000_0100, instr_out); end
            load_word(1, 32'h0000_0800, data_out);
        join
        #200;

        // Test 7: Arbitration (dWEN > cctrans)
        // Tests IDLE priority: dWEN[0] should be serviced before cctrans[1]
        $display("Test 7: Arbitration C0(dWEN) vs C1(cctrans)");
        core0_is_modified = 1'b0; core0_is_shared = 1'b0; 
        core1_is_modified = 1'b0; core1_is_shared = 1'b0; 
        fork
            store_word(0, 32'h0000_0100, 32'hC0FFEE00);
            begin #5; load_word(1, 32'h0000_0800, data_out); end
        join
        #200;

        // Test 8: Arbitration (dWEN > iREN)
        // Tests IDLE priority: dWEN[1] should be serviced before iREN[0]
        $display("Test 8: Arbitration C1(dWEN) vs C0(iREN)");
        core0_is_modified = 1'b0; core0_is_shared = 1'b0; 
        core1_is_modified = 1'b0; core1_is_shared = 1'b0; 
        fork
            store_word(1, 32'h0000_0E00, 32'hC0FFEE01);
            begin #5; run_pc(0, 32'h0000_0100, instr_out); end
        join
        #200;


        // Dump Memory
        $display("Preparing for Memory Dump");
        core1_is_modified = 1'b0; 
        core1_is_shared   = 1'b0;
        
        dump_memory();
        
        $display("Test finished");
        $stop;
    end

endmodule