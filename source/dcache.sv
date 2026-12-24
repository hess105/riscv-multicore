/*
  L1 data cache: 8 sets, 2 ways, 2-word blocks, write-back, LRU, MSI.

  Line state is encoded in valid/dirty: Invalid, Shared, Modified.

  Bus requests (held until dwait drops, one word per dwait):
    dWEN            write back a dirty victim
    dREN            fetch a block; with ccwrite, fetch it for writing
    ccwrite alone   upgrade Shared -> Modified

  Snoops: while ccwait is high the bus owns this cache and the CPU waits.
  ccinv asks to invalidate, cctrans answers "I hold this block Modified",
  and the bus then reads it from dstore, one word per dwait.
*/

`include "datapath_cache_if.vh"
`include "caches_if.vh"
`include "cpu_types_pkg.vh"

module dcache (
  input logic CLK, nRST,
  datapath_cache_if.cache dcif,
  caches_if.dcache cif
);
  import cpu_types_pkg::*;

  localparam SETS = 8;
  localparam WAYS = 2;

  typedef enum logic [2:0] {
    IDLE,          // serve hits
    WB0, WB1,      // write a victim back
    FILL0, FILL1,  // fetch a block
    FLUSH,         // after halt: find the next dirty line
    DONE
  } state_t;

  state_t state, next_state;
  dcache_frame [WAYS-1:0][SETS-1:0] frame, next_frame;
  logic [SETS-1:0] lru, next_lru;  // way to replace next
  logic [3:0]      flush_line, next_flush_line;  // {way, set}
  logic            link_valid, next_link_valid;  // lr/sc reservation
  logic [31:2]     link_addr, next_link_addr;

  dcachef_t addr, snoop;
  assign addr  = dcachef_t'(dcif.dmemaddr);
  assign snoop = dcachef_t'(cif.ccsnoopaddr);

  // ------------------------------------------------------------
  // Lookups
  // ------------------------------------------------------------
  logic [WAYS-1:0] match, snoop_match;
  logic            hit, hit_way, snoop_hit, snoop_way;

  always_comb begin
    for (int w = 0; w < WAYS; w++) begin
      match[w]       = frame[w][addr.idx].valid && (frame[w][addr.idx].tag == addr.tag);
      snoop_match[w] = frame[w][snoop.idx].valid && (frame[w][snoop.idx].tag == snoop.tag);
    end
  end

  assign hit       = |match;
  assign hit_way   = match[1];
  assign snoop_hit = |snoop_match;
  assign snoop_way = snoop_match[1];

  // Replace an empty way if there is one, otherwise the least recently used
  logic victim;
  assign victim = !frame[0][addr.idx].valid ? 1'b0 :
                  !frame[1][addr.idx].valid ? 1'b1 :
                  lru[addr.idx];

  // The line being written back: the victim, or the flush cursor
  logic         wb_way;
  logic [2:0]   wb_set;
  dcache_frame  wb_line;
  assign {wb_way, wb_set} = dcif.halt ? flush_line : {victim, addr.idx};
  assign wb_line          = frame[wb_way][wb_set];

  // sc only stores while the reservation from lr still stands
  logic sc, sc_fail, store;
  assign sc      = dcif.datomic && dcif.dmemWEN;
  assign sc_fail = sc && !(link_valid && link_addr == dcif.dmemaddr[31:2]);
  assign store   = dcif.dmemWEN && !sc_fail;

  // dwait also drops for snoop flush words, which are not this cache's own request
  logic granted;
  assign granted = !cif.dwait && !cif.ccwait;

  // ------------------------------------------------------------
  // State machine and outputs
  // ------------------------------------------------------------
  always_comb begin
    next_state      = state;
    next_frame      = frame;
    next_lru        = lru;
    next_flush_line = flush_line;
    next_link_valid = link_valid;
    next_link_addr  = link_addr;

    dcif.dhit     = 1'b0;
    dcif.dmemload = frame[hit_way][addr.idx].data[addr.blkoff];
    dcif.flushed  = 1'b0;

    cif.dREN    = 1'b0;
    cif.dWEN    = 1'b0;
    cif.ccwrite = 1'b0;
    cif.cctrans = 1'b0;
    cif.daddr   = '0;
    cif.dstore  = '0;

    case (state)
      IDLE: begin
        if (dcif.halt) begin
          next_state = FLUSH;
        end else if (!cif.ccwait && (dcif.dmemREN || dcif.dmemWEN)) begin
          if (sc_fail) begin
            dcif.dhit       = 1'b1;
            dcif.dmemload   = 32'd1;
            next_link_valid = 1'b0;
          end else if (hit) begin
            if (store && !frame[hit_way][addr.idx].dirty) begin
              // Shared: the other copy must be invalidated first
              cif.ccwrite = 1'b1;
              cif.daddr   = dcif.dmemaddr;
              dcif.dhit   = granted;
            end else begin
              dcif.dhit = 1'b1;
            end

            if (dcif.dhit) begin
              next_lru[addr.idx] = !hit_way;
              if (store) begin
                next_frame[hit_way][addr.idx].data[addr.blkoff] = dcif.dmemstore;
                next_frame[hit_way][addr.idx].dirty             = 1'b1;
                if (link_addr == dcif.dmemaddr[31:2]) next_link_valid = 1'b0;
              end
              if (sc) begin
                dcif.dmemload   = 32'd0;
                next_link_valid = 1'b0;
              end else if (dcif.datomic) begin  // lr
                next_link_valid = 1'b1;
                next_link_addr  = dcif.dmemaddr[31:2];
              end
            end
          end else begin
            next_state = (wb_line.valid && wb_line.dirty) ? WB0 : FILL0;
          end
        end
      end

      // A snoop may clean the victim while we wait for the bus; then skip it
      WB0, WB1: begin
        if (!wb_line.dirty) begin
          next_state = dcif.halt ? FLUSH : FILL0;
        end else begin
          cif.dWEN   = 1'b1;
          cif.daddr  = {wb_line.tag, wb_set, state == WB1, 2'b00};
          cif.dstore = wb_line.data[state == WB1];
          if (granted) begin
            if (state == WB0) begin
              next_state = WB1;
            end else begin
              next_frame[wb_way][wb_set].dirty = 1'b0;
              next_state = dcif.halt ? FLUSH : FILL0;
            end
          end
        end
      end

      FILL0, FILL1: begin
        cif.dREN    = 1'b1;
        cif.ccwrite = store;
        cif.daddr   = {addr.tag, addr.idx, state == FILL1, 2'b00};
        if (granted) begin
          next_frame[victim][addr.idx].data[state == FILL1] = cif.dload;
          if (state == FILL0) begin
            next_frame[victim][addr.idx].valid = 1'b0;  // old block is half gone
            next_state = FILL1;
          end else begin
            next_frame[victim][addr.idx].tag   = addr.tag;
            next_frame[victim][addr.idx].valid = 1'b1;
            next_frame[victim][addr.idx].dirty = store;
            next_lru[addr.idx]                 = !victim;
            next_state = IDLE;  // the access now hits
          end
        end
      end

      FLUSH: begin
        if (wb_line.valid && wb_line.dirty) begin
          next_state = WB0;
        end else if (&flush_line) begin
          next_state = DONE;
        end else begin
          next_flush_line = flush_line + 1'b1;
        end
      end

      DONE: dcif.flushed = 1'b1;

      default: next_state = IDLE;
    endcase

    // Snoops are answered in every state
    if (cif.ccwait) begin
      if (cif.ccinv && link_addr[31:3] == cif.ccsnoopaddr[31:3]) next_link_valid = 1'b0;

      if (snoop_hit) begin
        if (frame[snoop_way][snoop.idx].dirty) begin
          cif.cctrans = 1'b1;
          cif.dstore  = frame[snoop_way][snoop.idx].data[snoop.blkoff];
          if (!cif.dwait && snoop.blkoff) begin  // last word taken
            next_frame[snoop_way][snoop.idx].dirty = 1'b0;
            if (cif.ccinv) next_frame[snoop_way][snoop.idx].valid = 1'b0;
          end
        end else if (cif.ccinv) begin
          next_frame[snoop_way][snoop.idx].valid = 1'b0;
        end
      end
    end
  end

  always_ff @(posedge CLK, negedge nRST) begin
    if (!nRST) begin
      state      <= IDLE;
      frame      <= '0;
      lru        <= '0;
      flush_line <= '0;
      link_valid <= 1'b0;
      link_addr  <= '0;
    end else begin
      state      <= next_state;
      frame      <= next_frame;
      lru        <= next_lru;
      flush_line <= next_flush_line;
      link_valid <= next_link_valid;
      link_addr  <= next_link_addr;
    end
  end

endmodule
