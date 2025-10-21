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
    FULLSTOP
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

state_t state, next_state;

dcache_frame [7:0] way0;
dcache_frame [7:0] way1;
dcache_frame way0_write;
dcache_frame way1_write;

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
assign dhit = hit_way0 || hit_way1;

// #######################
// Primary Register Block
// #######################
always_ff @(posedge CLK, negedge nRST) begin
    if (~nRST) begin
        way0 <= '0;
        way1 <= '0;
        hit_count <= '0;
        state <= COMPARE;
        last_recently_used <= '1;
        idx <= '0;
    end else begin
        way0[daddr.idx] <= way0_write;
        way1[daddr.idx] <= way1_write;
        hit_count <= next_hit_count;
        state <= next_state;
        last_recently_used <= next_last_recently_used;
        idx <= next_idx;
    end
end

always_comb begin

    // Default Values
    next_state = state;
    next_idx = idx;

    // Start actual transition decisions
    unique casez (state)

        COMPARE: begin
            if (dcif.halt) begin
                next_state = FLUSH0;
            end else if (~dhit && (way0[daddr.idx].dirty || way1[daddr.idx].dirty)) begin
                next_state = WB0;
            end else if (~dhit && ~(way0[daddr.idx].dirty || way1[daddr.idx].dirty)) begin
                next_state = ALL0;
            end
        end

        WB0: if (~cif.dwait) next_state = WB1;

        WB1: if (~cif.dwait) next_state = ALL0;

        ALL0: if (~cif.dwait) next_state = ALL1;
        
        ALL1: if (~cif.dwait) next_state = COMPARE;
        
        FLUSH0: begin
            if (idx == 8) begin
                next_state = HITCNT;
            end else if (idx < 8) begin
                if (way0[idx[2:0]].dirty || way1[idx[2:0]].dirty) begin
                    next_state = cif.dwait ? FLUSH0: FLUSH1;
                end else begin
                    next_idx = idx + 1;
                end
            end
        end
        
        FLUSH1: begin
            if (~cif.dwait) next_state = FLUSH0;
        end
        
        HITCNT: if (~cif.dwait) next_state = FULLSTOP;
        
        default: next_state = state;
        
    endcase

end

// ############################
// State Combinational Outputs
// ############################

always_comb begin

    // Way 0 Initial Write Definitions
    way0_write.valid = way0[daddr.idx].valid;
    way0_write.dirty = way0[daddr.idx].dirty;
    way0_write.tag = way0[daddr.idx].tag;
    way0_write.data[0] = way0[daddr.idx].data[0];
    way0_write.data[1] = way0[daddr.idx].data[1];


    // Way 1 Initial Write Definitions
    way1_write.valid = way1[daddr.idx].valid;
    way1_write.dirty = way1[daddr.idx].dirty;
    way1_write.tag = way1[daddr.idx].tag;
    way1_write.data[0] = way1[daddr.idx].data[0];
    way1_write.data[1] = way1[daddr.idx].data[1];

    // Other initial values
    dcif.dhit = '0;
    dcif.dmemload = '0;
    cif.dstore = '0;
    cif.daddr = '0;
    cif.dWEN = '0;
    cif.dREN = '0;
    next_hit_count = hit_count;
    next_last_recently_used = last_recently_used;

    case (state)
        COMPARE: begin
            if (dcif.halt) begin
                next_hit_count = hit_count;
            end else if (dcif.dmemREN) begin
                if (hit_way0) begin
                    dcif.dhit = 1'b1;
                    dcif.dmemload = way0[daddr.idx].data[daddr.blkoff];
                    next_last_recently_used[daddr.idx] = 1'b0;
                    next_hit_count = hit_count + 1;
                end else if (hit_way1) begin
                    dcif.dhit = 1'b1;
                    dcif.dmemload = way1[daddr.idx].data[daddr.blkoff];
                    next_last_recently_used[daddr.idx] = 1'b1;
                    next_hit_count = hit_count + 1;
                end
            end else if (dcif.dmemWEN) begin
                if (hit_way0) begin
                    dcif.dhit = 1'b1;
                    way0_write.dirty = 1'b1;
                    next_last_recently_used[daddr.idx] = 1'b0;
                    next_hit_count = hit_count + 1;
                    if (daddr.blkoff == 0) begin
                        way0_write.data[0] = dcif.dmemstore;
                    end else begin
                        way0_write.data[1] = dcif.dmemstore;
                    end
                end else if (hit_way1) begin
                    dcif.dhit = 1'b1;
                    way1_write.dirty = 1'b1;
                    next_last_recently_used[daddr.idx] = 1'b1;
                    next_hit_count = hit_count + 1;
                    if (daddr.blkoff == 0) begin
                        way1_write.data[0] = dcif.dmemstore;
                    end else begin
                        way1_write.data[1] = dcif.dmemstore;
                    end
                end
            end
        end

        WB0: begin
            cif.dWEN = 1'b1;
            if (last_recently_used[daddr.idx]) begin
                cif.daddr = {way0[daddr.idx].tag, daddr.idx, 3'b000};
                cif.dstore = way0[daddr.idx].data[0];
            end else begin
                cif.daddr = {way1[daddr.idx].tag, daddr.idx, 3'b000};
                cif.dstore = way1[daddr.idx].data[0];
            end
        end
        WB1: begin
            cif.dWEN = 1'b1;
            if (last_recently_used[daddr.idx]) begin
                cif.daddr = {way0[daddr.idx].tag, daddr.idx, 3'b100};
                cif.dstore = way0[daddr.idx].data[1];
            end else begin
                cif.daddr = {way1[daddr.idx].tag, daddr.idx, 3'b100};
                cif.dstore = way1[daddr.idx].data[1];
            end
        end
        ALL0: begin
            cif.dREN = 1'b1;
            cif.daddr = {daddr.tag, daddr.idx, 3'b000};
            if (last_recently_used[daddr.idx]) begin
                way0_write.data[0] = cif.dload; // assign data0 in way0 to dload
            end else begin
                way1_write.data[0] = cif.dload; // assign data0 in way1 to dload
            end
        end
        ALL1: begin
            cif.dREN = 1'b1;
            cif.daddr = {daddr.tag, daddr.idx, 3'b100};
            if (last_recently_used[daddr.idx]) begin
                if (~cif.dwait) begin
                    way0_write.data[1] = cif.dload; // assign data1 in way0 to dload
                    way0_write.tag = daddr.tag ; // update tag
                    way0_write.valid = 1'b1; // update valid bit
                    way0_write.dirty = 1'b0; // update dirty bit
                end
            end else begin
                if (~cif.dwait) begin
                    way1_write.data[1] = cif.dload; // assign data1 in way1 to dload
                    way1_write.tag = daddr.tag; // update tag
                    way1_write.valid = 1'b1; // update valid bit
                    way1_write.dirty = 1'b0; // update dirty bit
                end
            end
        end

        FLUSH0: begin
            cif.dWEN = 1'b1;
            if (way0[idx[2:0]].dirty) begin
                cif.daddr = {way0[idx[2:0]].tag, idx[2:0], 3'b000};
                cif.dstore = way0[idx[2:0]].data[0];
            end else if (way1[idx[2:0]].dirty) begin
                cif.daddr = {way1[idx[2:0]].tag, idx[2:0], 3'b000};
                cif.dstore = way1[idx[2:0]].data[0];
            end
		end

        FLUSH1: begin
            cif.dWEN = 1'b1;
            if (way0[idx[2:0]].dirty) begin
                cif.daddr = {way0[idx[2:0]].tag, idx[2:0], 3'b100};
                cif.dstore = way0[idx[2:0]].data[1];
            end else if (way1[idx[2:0]].dirty) begin
                cif.daddr = {way1[idx[2:0]].tag, idx[2:0], 3'b100};
                cif.dstore = way1[idx[2:0]].data[1];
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
