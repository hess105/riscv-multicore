`include "caches_if.vh"
`include "cpu_types_pkg.vh"

typedef enum logic [3:0]{ 
    COMPARE,
    WB0,
    WB1,
    ALL0,
    ALL1,
    FLUSH0,
    FLUSH1,
    HITCNT,
    FULLSTOP,
    FLUSH2
} state_t;

module dcache (
    input logic CLK, nRST,
    datapath_cache_if.dcache dcif,
    caches_if.dcache cif
);

import cpu_types_pkg::*;

// ######
// Notes
// ######

// DCIF INPUTS 
    // dcif.dmemaddr    - input address
    // dcif.halt        - halt signal
    // dcif.dmemREN     - Read from Memory
    // dcif.dmemWEN     - Write to Memory
    // dcif.dmemstore   - word to store
// DCIF OUTPUTS
    // dcif.dhit        -
    // dcif.dmemload    -
    // dcif.flushed     -

// CIF INPUTS
    // cif.dwait        -
    // cif.dload        -
    // cif.ccwait       - CACHE COREHENCE
    // cif.ccinv        - CACHE COREHENCE
    // cif.ccsnoopaddr  - CACHE COREHENCE
// CIF OUTPUTS
    // cif.dREN         -
    // cif.dWEN         -
    // cif.daddr        -
    // cif.dstore       -
    // cif.ccwrite      - CACHE COREHENCE
    // cif.cctrans      - CACHE COREHENCE

// ##############
// Initalization
// ##############

state_t state, next_state, old_state;

dcache_frame [7:0] way0;
dcache_frame [7:0] way1;
// dcache_frame way0_write;
// dcache_frame way1_write;

// Last recently used way to determine which one to get rid of if we need too
// 0 is way0 used last
// 1 is way1 used last
logic [7:0] last_recently_used, next_last_recently_used; 

// Initialize daddr as format type to make it easier to parse
dcachef_t daddr;
always_comb daddr = dcachef_t'(dcif.dmemaddr);

// ###################################
// dhit Recognition and Counter Logic
// ###################################

logic hit_way0;
logic hit_way1;
logic dhit;
word_t hit_count, next_hit_count;
logic [3:0] idx, next_idx;

assign hit_way0 = ((daddr.tag == way0[daddr.idx].tag) && (way0[daddr.idx].valid));
assign hit_way1 = ((daddr.tag == way1[daddr.idx].tag) && (way1[daddr.idx].valid));
assign dhit = (hit_way0 || hit_way1) && (dcif.dmemREN || dcif.dmemWEN);

logic evict_way1;
assign evict_way1 = last_recently_used[daddr.idx]; // 0=evict way0, 1=evict way1
logic victim_dirty;
assign victim_dirty = evict_way1 ? way1[daddr.idx].dirty : way0[daddr.idx].dirty;

// #######################
// Primary Register Block
// #######################
always_ff @(posedge CLK, negedge nRST) begin
    if (~nRST) begin
        way0 <= '0;
        way1 <= '0;
        hit_count <= '0;
        state <= COMPARE;
        old_state <= COMPARE;
        last_recently_used <= '0;
        idx <= '0;
    end else begin
        // way0[daddr.idx] <= way0_write;
        // way1[daddr.idx] <= way1_write;
        hit_count <= next_hit_count;
        state <= next_state;
        last_recently_used <= next_last_recently_used;
        idx <= next_idx;
        old_state <= state;

        // Handle Write-Hits
        if (state == COMPARE && dcif.dmemWEN && dhit) begin
            if (hit_way0) begin
                way0[daddr.idx].data[daddr.blkoff] <= dcif.dmemstore;
                way0[daddr.idx].dirty <= 1'b1;
            end else if (hit_way1) begin
                way1[daddr.idx].data[daddr.blkoff] <= dcif.dmemstore;
                way1[daddr.idx].dirty <= 1'b1;
            end
        end

        // Handle allocation
        if (state == ALL0 && ~cif.dwait) begin
            if (evict_way1) way1[daddr.idx].data[0] <= cif.dload;
            else            way0[daddr.idx].data[0] <= cif.dload;
        end
        
        // Handle allocation 
        if (state == ALL1 && ~cif.dwait) begin
            if (evict_way1) begin
                way1[daddr.idx].data[1] <= cif.dload;
                way1[daddr.idx].tag <= daddr.tag;
                way1[daddr.idx].valid <= 1'b1;
                way1[daddr.idx].dirty <= 1'b0; 
            end else begin
                way0[daddr.idx].data[1] <= cif.dload;
                way0[daddr.idx].tag <= daddr.tag;
                way0[daddr.idx].valid <= 1'b1;
                way0[daddr.idx].dirty <= 1'b0;
            end
        end
        
        // Handle Flush
        if (state == FLUSH2 && ~cif.dwait) begin
            if(way0[idx].dirty) begin 
                 way0[idx].dirty <= 1'b0; 
            end else if (way1[idx].dirty) begin 
                 way1[idx].dirty <= 1'b0;
            end
        end
    end
end

always_comb begin

    // Default Values
    next_state = state;
    next_idx = idx;
    next_last_recently_used = last_recently_used;
    next_hit_count = hit_count;

    // Start actual transition decisions
    unique casez (state)

        COMPARE: begin
            if (dcif.halt) begin
                next_state = FLUSH0;
                next_idx = '0; // Start flush from index 0
            end else if ((dcif.dmemREN || dcif.dmemWEN) && !dhit) begin
                if (victim_dirty) begin
                    next_state = WB0;
                end else begin
                    next_state = ALL0;
                end
            
            // Handle hit counting and LRU update on a hit
            end else if (dhit && (old_state != ALL0) && (dcif.dmemREN || dcif.dmemWEN)) begin
                next_hit_count = hit_count + 1;
                if (hit_way0) next_last_recently_used[daddr.idx] = 1'b1; // Way 1 is now LRU
                if (hit_way1) next_last_recently_used[daddr.idx] = 1'b0; // Way 0 is now LRU
            end
        end

        WB0: if (~cif.dwait) next_state = WB1;

        WB1: if (~cif.dwait) next_state = ALL0;

        ALL0: if (~cif.dwait) next_state = ALL1;
        
        ALL1: if (~cif.dwait) next_state = COMPARE;
        
        FLUSH0: begin
            if (idx == 8) begin
                next_state = HITCNT;
            end else if (way0[idx].dirty || way1[idx].dirty) begin
                next_state = FLUSH1;
            end else begin
                next_idx = idx + 1;
            end
        end
        
        FLUSH1: begin
            if (~cif.dwait) next_state = FLUSH2;
        end

        FLUSH2: begin 
            if (~cif.dwait) begin
                // next_idx = idx + 1; 
                if (way0[idx].dirty || way1[idx].dirty) begin
                    next_state = FLUSH1;
                end else begin
                    next_idx = idx + 1;
                    next_state = FLUSH0;
                end
            end
        end
        
        HITCNT: if (~cif.dwait) next_state = FULLSTOP;
        
        default: next_state = state;
        
    endcase

end

// ############################
// State Combinational Outputs
// ############################

always_comb begin

    dcif.dhit = dhit;
    dcif.dmemload = '0;
    dcif.flushed = 1'b0;
    
    cif.dstore = '0;
    cif.daddr = '0;
    cif.dWEN = 1'b0;
    cif.dREN = 1'b0;

    // Handle read-hits (Write-hits handled in always_ff block)
    if (state == COMPARE && dcif.dmemREN && dhit) begin
        if (hit_way0) begin
            dcif.dmemload = way0[daddr.idx].data[daddr.blkoff];
        end else begin 
            dcif.dmemload = way1[daddr.idx].data[daddr.blkoff];
        end
    end

    case (state)

        WB0: begin
            cif.dWEN = 1'b1;
            if (evict_way1) begin
                cif.daddr = {way1[daddr.idx].tag, daddr.idx, 1'b0, 2'b00};
                cif.dstore = way1[daddr.idx].data[0];
            end else begin
                cif.daddr = {way0[daddr.idx].tag, daddr.idx, 1'b0, 2'b00};
                cif.dstore = way0[daddr.idx].data[0];
            end
        end
        WB1: begin
            cif.dWEN = 1'b1;
            if (evict_way1) begin
                cif.daddr = {way1[daddr.idx].tag, daddr.idx, 1'b1, 2'b00};
                cif.dstore = way1[daddr.idx].data[1];
            end else begin
                cif.daddr = {way0[daddr.idx].tag, daddr.idx, 1'b1, 2'b00};
                cif.dstore = way0[daddr.idx].data[1];
            end
        end
        ALL0: begin
            cif.dREN = 1'b1;
            cif.daddr = {daddr.tag, daddr.idx, 1'b0, 2'b00};
        end
        ALL1: begin
            cif.dREN = 1'b1;
            cif.daddr = {daddr.tag, daddr.idx, 1'b1, 2'b00};
        end

        FLUSH0: begin

		end

        FLUSH1: begin
            cif.dWEN = 1'b1;
            if (way0[idx].dirty) begin
                cif.daddr = {way0[idx].tag, idx[2:0], 1'b0, 2'b00};
                cif.dstore = way0[idx].data[0];
            end else if (way1[idx].dirty) begin
                cif.daddr = {way1[idx].tag, idx[2:0], 1'b0, 2'b00};
                cif.dstore = way1[idx].data[0];
            end
		end

        FLUSH2: begin // Write word 1
            cif.dWEN = 1'b1;
            if (way0[idx].dirty) begin
                cif.daddr = {way0[idx].tag, idx[2:0], 1'b1, 2'b00};
                cif.dstore = way0[idx].data[1];
            end else if (way1[idx].dirty) begin
                cif.daddr = {way1[idx].tag, idx[2:0], 1'b1, 2'b00};
                cif.dstore = way1[idx].data[1];
            end
        end

        HITCNT: begin
			cif.dWEN = 1'b1;
            cif.daddr = 32'h00003100;
            cif.dstore = hit_count; 
		end

        FULLSTOP: begin
            dcif.flushed = 1'b1;
        end

        default: begin
            cif.dWEN = 1'b0;
            cif.dREN = 1'b0;
        end
    endcase
end

endmodule
