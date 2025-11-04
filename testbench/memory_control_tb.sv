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

    import cpu_types_pkg::*;

    parameter PERIOD = 10;

    test_type LorW;

    logic CLK = 0, nRST;
    logic halt = 0;

    // clock
    // Clock was wrong
    //always #(PERIOD/2) CLK++;
    always #(PERIOD/2) CLK = ~CLK;

    caches_if cif0();
    caches_if cif1();
    cache_control_if ccif(cif0, cif1); 
    cpu_ram_if ramif();

    memory_control DUT( .CLK(CLK), .nRST(nRST), .ccif(ccif));

    ram RAM(
        .CLK(CLK), 
        .nRST(nRST), 
        .halt(halt), 
        .ramif(ramif)
    );

    assign ramif.ramaddr  = ccif.ramaddr;
    assign ramif.ramstore = ccif.ramstore;
    assign ramif.ramREN   = ccif.ramREN;
    assign ramif.ramWEN   = ccif.ramWEN;
    assign ccif.ramload   = ramif.ramload;
    assign ccif.ramstate  = ramif.ramstate;

    // nRST
    task automatic reset();
    begin
        cif0.iREN   = 1'b0; cif0.dREN   = 1'b0; cif0.dWEN   = 1'b0;
        cif0.iaddr  = '0;   cif0.daddr  = '0;   cif0.dstore = '0;
        cif0.ccwrite= 1'b0; cif0.cctrans= 1'b0;
        
        cif1.iREN   = 1'b0; cif1.dREN   = 1'b0; cif1.dWEN   = 1'b0;
        cif1.iaddr  = '0;   cif1.daddr  = '0;   cif1.dstore = '0;
        cif1.ccwrite= 1'b0; cif1.cctrans= 1'b0;

        LorW = INIT;
        nRST = 1'b0;
        @(posedge CLK); @(posedge CLK); @(posedge CLK);
        nRST = 1'b1;
        @(posedge CLK);
    end
    endtask

    // Store WORD (Write-Back)
    task automatic store_word(input int cache_num, input word_t addr, input block_t data);
    begin
        LorW = STORE_DATA;
        $display("[%0t] TB: Core %0d >> REQ_WRITEBACK at %h", $time, cache_num, addr);
        if (cache_num == 0) begin
            cif0.daddr = addr;
            cif0.dwrite = data;
            cif0.dWEN = 1'b1;
            wait (cif0.dwait == 0); @(posedge CLK); // Wait for IDLE
            cif0.dWEN = 1'b0;
            wait (cif0.dwait == 1); @(posedge CLK); // Wait for grant
            wait (cif0.dwait == 0); // Wait for transaction to complete
            $display("[%0t] TB: Core 0 << WRITEBACK complete", $time);
        end else begin
            cif1.daddr = addr;
            cif1.dwrite = data;
            cif1.dWEN = 1'b1;
            wait (cif1.dwait == 0); @(posedge CLK);
            cif1.dWEN = 1'b0;
            wait (cif1.dwait == 1); @(posedge CLK);
            wait (cif1.dwait == 0);
            $display("[%0t] TB: Core 1 << WRITEBACK complete", $time);
        end
    end
    endtask

    // Load WORD (Coherent Data Read)
    task automatic load_word(input int cache_num, input word_t addr, output block_t data);
    begin
        LorW = LOAD_DATA;
        $display("[%0t] TB: Core %0d >> REQ_DATA_READ (cctrans) at %h", $time, cache_num, addr);
        if (cache_num == 0) begin
            cif0.daddr = addr;
            cif0.cctrans = 1'b1; // Use cctrans for coherent read
            wait (cif0.dwait == 0); @(posedge CLK);
            cif0.cctrans = 1'b0;
            wait (cif0.dwait == 1); @(posedge CLK);
            wait (cif0.dwait == 0);
            data = cif0.dload;
            $display("[%0t] TB: Core 0 << RECV_DATA block: %h", $time, data[63:32]);
        end else begin
            cif1.daddr = addr;
            cif1.cctrans = 1'b1;
            wait (cif1.dwait == 0); @(posedge CLK);
            cif1.cctrans = 1'b0;
            wait (cif1.dwait == 1); @(posedge CLK);
            wait (cif1.dwait == 0);
            data = cif1.dload;
            $display("[%0t] TB: Core 1 << RECV_DATA block: %h", $time, data[63:32]);
        end
    end
    endtask
    
    // Load INSTRUCTION
    task automatic run_pc(input int cache_num, input word_t pc, output block_t instr);
    begin
        LorW = LOAD_INSTR;
        $display("\n[%0t] TB: Core %0d >> REQ_INSTR at %h", $time, cache_num, pc);
        if (cache_num == 0) begin
            cif0.iaddr = pc;
            cif0.iREN = 1'b1;
            wait (cif0.iwait == 0); @(posedge CLK);
            cif0.iREN = 1'b0;
            wait (cif0.iwait == 1); @(posedge CLK);
            wait (cif0.iwait == 0);
            instr = cif0.iload;
            $display("[%0t] TB: Core 0 << RECV_INSTR block: %h", $time, instr[63:32]);
        end else begin
            cif1.iaddr = pc;
            cif1.iREN = 1'b1;
            wait (cif1.iwait == 0); @(posedge CLK);
            cif1.iREN = 1'b0;
            wait (cif1.iwait == 1); @(posedge CLK);
            wait (cif1.iwait == 0);
            instr = cif1.iload;
            $display("[%0t] TB: Core 1 << RECV_INSTR block: %h", $time, instr[63:32]);
        end
    end
    endtask

    // Dump Memory (Simplified)
    task automatic dump_memory();
        LorW = DUMP_MEM;
        $display("Dumping Memory");
        // check the RAM module's internal memory directly
        for (int i = 0; i < 64; i=i+1) begin // Check first 64 words
            if (RAM.ram[i] != '0) begin
                $display("MEM[%h] = %h", i*4, RAM.ram[i]);
            end
        end
    endtask

    // Mock Core 0's cache state (for when C1 requests)
    logic core0_is_modified = 1'b0;
    logic core0_is_shared = 1'b0;
    block_t core0_data_block = 256'hCAFE_BABE_0000_0000;

    always @(posedge CLK) begin
        if (cif0.snoop_req) begin
            $display("[%0t] TB: Core 0 << SNOOP REQ for %h", $time, cif0.snoop_addr);
            if (core0_is_modified) begin
                $display("    (Core 0 has in M state)");
                cif0.dhitM = 1'b1;
            end
            else if (core0_is_shared) begin
                $display("(Core 0 has in S state, providing data)");
                cif0.dhitM = 1'b0;
                cif0.dread = core0_data_block; // Provide data for cache-to-cache
            end else begin
                $display("(Core 0 has in I state)");
                cif0.dhitM = 1'b0; // Is not modified
            end
        end else begin
            cif0.dhitM = 1'b0; // Default no hit
            cif0.dread = 256'b0;
        end
    end

    // Mock Core 1's cache state (for when C0 requests)
    logic core1_is_modified = 1'b0;
    logic core1_is_shared = 1'b0;
    block_t core1_data_block = 256'hFEED_FACE_0000_0000;

    always @(posedge CLK) begin
        if (cif1.snoop_req) begin
            $display("[%0t] TB: Core 1 << SNOOP REQ for %h", $time, cif1.snoop_addr);
            if (core1_is_modified) begin
                $display("(Core 1 has in M state)");
                cif1.dhitM = 1'b1;
            end
            else if (core1_is_shared) begin
                $display("(Core 1 has in S state, providing data)");
                cif1.dhitM = 1'b0;
                cif1.dread = core1_data_block;
            end else begin
                $display("(Core 1 has in I state)");
                cif1.dhitM = 1'b0;
            end
        end else begin
            cif1.dhitM = 1'b0;
            cif1.dread = 256'b0;
        end
    end


    // MAIN TEST SEQUENCE
    block_t data_out;
    block_t instr_out;
    
    initial begin
        $display("Starting memory_control_tb (Lab 10)");
        
        // Initialize some RAM values
        RAM.ram[32'h0000_0100 >> 2] = 32'hAAAA_AAAA; // Word at 0x100
        RAM.ram[32'h0000_0104 >> 2] = 32'hBBBB_BBBB;
        RAM.ram[32'h0000_0200 >> 2] = 32'hDEAD_BEEF;
        RAM.ram[32'h0000_0800 >> 2] = 32'h0101_0101;
        
        reset();
        
        // Test 1: Core 0 Instruction Read (Non-coherent)
        // This should trigger the INST_READ path and read from RAM
        run_pc(0, 32'h0000_0100, instr_out);
        #50;

        // Test 2: Core 1 Data Read (Snoop Miss / "I" state)
        // C0 is in Invalid state.
        // FSM should go: IDLE -> ARBITRATE -> SNOOP -> ... -> LOAD_WORD1_RAM
        $display("\n--- Test 2: C1 Read, C0 is 'I' ---");
        core0_is_modified = 1'b0;
        core0_is_shared = 1'b0;
        load_word(1, 32'h0000_0200, data_out);
        #100;

        // Test 3: Core 0 Data Read (Snoop Hit / "S" state)
        // C1 has it in Shared (S) state.
        // FSM should go: IDLE -> ARBITRATE -> SNOOP -> LOAD_WORD0_CACHE -> ... -> IDLE
        $display("Test 3: C0 Read, C1 is 'S'");
        core1_is_modified = 1'b0;
        core1_is_shared = 1'b1;
        core1_data_block = 256'hFEEDFACE_11111111_00_00; // Set mock data
        load_word(0, 32'h0000_0300, data_out);
        #100;
        
        // Test 4: Core 1 Data Read (Snoop Hit / "M" state)
        // C0 has it in Modified (M) state.
        // FSM should go: IDLE -> ARBITRATE -> SNOOP -> LOAD_WORD0_RAM
        $display("Test 4: C1 Read, C0 is 'M'");
        core0_is_modified = 1'b1; // C0 has dirty data
        core0_is_shared = 1'b0;
        load_word(1, 32'h0000_0400, data_out);
        #100;

        // Test 5: Core 0 Write-Back
        // This should trigger the WRITEBACK path
        $display("Test 5: C0 Write-Back");
        store_word(0, 32'h0000_0800, 256'h1234_5678_ABCD_EF00);
        #100;

        // Test 6: Arbitration (dREN vs iREN)
        // dREN (C1) should have priority over iREN (C0)
        $display("Test 6: Arbitration C0(iREN) vs C1(dREN)");
        core0_is_modified = 1'b0; core0_is_shared = 1'b0; // C0 in 'I' state
        fork
            run_pc(0, 32'h0000_0A00, instr_out);
            load_word(1, 32'h0000_0B00, data_out);
        join
        #200;

        dump_memory();
        $display("Test finished");
        $stop;
    end

endmodule