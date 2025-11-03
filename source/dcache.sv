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
  input  logic CLK, nRST,
  datapath_cache_if.dcache dcif,
  caches_if.dcache cif,
  input  logic ihit
);

import cpu_types_pkg::*;

// state and arrays
state_t state, next_state;

dcache_frame [7:0] way0, way1;
dcache_frame way0_write, way1_write;

// MRU bit per index: 0 means way0 was MRU, 1 means way1 was MRU
logic [7:0] last_recently_used, next_last_recently_used;

// address view of the current request
dcachef_t daddr, daddr_l, next_daddr_l;
always_comb daddr = dcachef_t'(dcif.dmemaddr);

// hit detection and optional hit counter
logic hit_way0, hit_way1, dhit;
word_t hit_count, next_hit_count;

// flush sweep
logic [3:0] idx, next_idx;
logic flush_way0, next_flush_way0;

// victim choice for a new miss (comb)
logic victim_is_way0_c, v_valid_c, v_dirty_c;

// latched miss context (held stable across WB/allocate)
logic [2:0] m_idx, next_m_idx;
logic [DTAG_W-1:0] m_tag, next_m_tag;
logic m_victim_is_way0, next_m_victim_is_way0;
logic m_v_valid, next_m_v_valid;
logic m_v_dirty, next_m_v_dirty;
logic m_is_store, next_m_is_store;
word_t m_store_data, next_m_store_data;
logic m_blkoff, next_m_blkoff;

// pulse used to mark the cycle we can complete the stalled miss
logic serve_fill, next_serve_fill;

// which index we write on this cycle
logic [2:0] widx;
always_comb begin
  unique case (state)
    FLUSH0: widx = idx[2:0];
    FLUSH1: widx = idx[2:0];
    WB0: widx = m_idx;
    WB1: widx = m_idx;
    ALL0: widx = m_idx;
    ALL1: widx = m_idx;
    default: widx = daddr.idx;
  endcase
end

assign hit_way0 = way0[daddr.idx].valid && (way0[daddr.idx].tag == daddr.tag);
assign hit_way1 = way1[daddr.idx].valid && (way1[daddr.idx].tag == daddr.tag);
assign dhit = hit_way0 || hit_way1;

// victim select policy:
// 1) allocate into an invalid way if one exists
// 2) otherwise evict the LRU (opposite of our MRU bit)
logic lru_is_way0;
always_comb begin

  lru_is_way0 = ~last_recently_used[daddr.idx];

  if (!way0[daddr.idx].valid) begin
    victim_is_way0_c = 1'b1;
  end else if (!way1[daddr.idx].valid) begin
    victim_is_way0_c = 1'b0;
  end else begin
    victim_is_way0_c = lru_is_way0;
  end

  // recall ... name = logic signal ? TRUE : FALSE
  v_valid_c = victim_is_way0_c ? way0[daddr.idx].valid : way1[daddr.idx].valid;
  v_dirty_c = victim_is_way0_c ? way0[daddr.idx].dirty : way1[daddr.idx].dirty;
end

always_ff @(posedge CLK, negedge nRST) begin
  if (~nRST) begin
    way0 <= '0; way1 <= '0;
    hit_count <= '0; state <= COMPARE;
    last_recently_used <= '1;
    idx <= '0; flush_way0 <= 1'b0;

    m_idx <= '0; m_tag <= '0; m_victim_is_way0 <= 1'b0;
    m_v_valid <= 1'b0; m_v_dirty <= 1'b0;
    m_is_store <= 1'b0; m_store_data <= '0; m_blkoff <= 1'b0;
    daddr_l <= '0;

    serve_fill <= 1'b0;

  end else begin
    way0[widx] <= way0_write;
    way1[widx] <= way1_write;
    hit_count <= next_hit_count;
    state <= next_state;
    last_recently_used <= next_last_recently_used;
    idx <= next_idx; flush_way0 <= next_flush_way0;

    m_idx <= next_m_idx; m_tag <= next_m_tag;
    m_victim_is_way0 <= next_m_victim_is_way0;
    m_v_valid <= next_m_v_valid; m_v_dirty <= next_m_v_dirty;
    m_is_store <= next_m_is_store;
    m_store_data <= next_m_store_data;
    m_blkoff <= next_m_blkoff;
    daddr_l <= next_daddr_l;

    serve_fill <= next_serve_fill;
  end
end

// Next State Logic
always_comb begin
  next_state = state;
  next_idx = idx;
  next_flush_way0 = flush_way0;

  next_m_idx = m_idx;
  next_m_tag = m_tag;
  next_m_victim_is_way0 = m_victim_is_way0;
  next_m_v_valid = m_v_valid;
  next_m_v_dirty = m_v_dirty;
  next_m_is_store = m_is_store;
  next_m_store_data = m_store_data;
  next_m_blkoff = m_blkoff;

  next_serve_fill = 1'b0;

  unique case (state)
    COMPARE: begin
      if (dcif.halt) begin
        next_idx = '0;
        next_state = FLUSH0;

      end else if (~dhit && v_valid_c && v_dirty_c && (dcif.dmemREN || dcif.dmemWEN)) begin
        // miss with dirty victim: capture and go writeback
        next_m_idx = daddr.idx;
        next_m_tag = daddr.tag;
        next_m_victim_is_way0 = victim_is_way0_c;
        next_m_v_valid = v_valid_c;
        next_m_v_dirty = v_dirty_c;
        next_m_is_store = dcif.dmemWEN;
        next_m_store_data = dcif.dmemstore;
        next_m_blkoff = daddr.blkoff[0];
        next_state = WB0;

      end else if (~dhit && (dcif.dmemREN || dcif.dmemWEN)) begin
        // miss without dirty victim: capture and allocate
        next_m_idx = daddr.idx;
        next_m_tag = daddr.tag;
        next_m_victim_is_way0 = victim_is_way0_c;
        next_m_v_valid = v_valid_c;
        next_m_v_dirty = v_dirty_c;
        next_m_is_store = dcif.dmemWEN;
        next_m_store_data = dcif.dmemstore;
        next_m_blkoff = daddr.blkoff[0];
        next_state = ALL0;
      end
    end

    WB0: if (~cif.dwait) next_state = WB1;
    WB1: if (~cif.dwait) next_state = ALL0;
    ALL0: if (~cif.dwait) next_state = ALL1;
    ALL1: if (~cif.dwait) begin
      // line is now in the cache; allow the waiting access to complete
      next_state = COMPARE;
      next_serve_fill = 1'b1;
    end

    // flush walks all indices and flushes both ways if needed
    FLUSH0: begin
      if (idx == 8) begin
        next_state = HITCNT;
      end else begin
        if (way0[idx[2:0]].dirty) begin
          next_flush_way0 = 1'b1;
          next_state = (cif.dwait) ? FLUSH0 : FLUSH1;
        end else if (way1[idx[2:0]].dirty) begin
          next_flush_way0 = 1'b0;
          next_state = (cif.dwait) ? FLUSH0 : FLUSH1;
        end else begin
          next_idx = idx + 1;
          next_state = FLUSH0;
        end
      end
    end

    FLUSH1: if (~cif.dwait) next_state = FLUSH0;

    HITCNT: if (~cif.dwait) next_state = FULLSTOP;

    default: ;
  endcase
end

// outputs and writes
logic new_access;
logic both_hit;

always_comb begin
  // default writebacks for whichever set we're touching
  way0_write.valid = way0[widx].valid;
  way0_write.dirty = way0[widx].dirty;
  way0_write.tag = way0[widx].tag;
  way0_write.data[0] = way0[widx].data[0];
  way0_write.data[1] = way0[widx].data[1];

  way1_write.valid = way1[widx].valid;
  way1_write.dirty = way1[widx].dirty;
  way1_write.tag = way1[widx].tag;
  way1_write.data[0] = way1[widx].data[0];
  way1_write.data[1] = way1[widx].data[1];

  dcif.dhit = 1'b0;
  dcif.dmemload = '0;
  dcif.flushed = 1'b0;

  cif.dWEN = 1'b0;
  cif.dREN = 1'b0;
  cif.daddr = '0;
  cif.dstore = '0;

  next_hit_count = hit_count;
  next_last_recently_used = last_recently_used;

  next_daddr_l = daddr;

  unique case (state)
    // on a hit, return data immediately and update MRU
    COMPARE: begin
      next_daddr_l = daddr;

      new_access = (daddr != daddr_l);
      both_hit = (dcif.dmemREN || dcif.dmemWEN) && dhit && ihit;

      if (dcif.dmemREN && hit_way0) begin
        dcif.dhit = 1'b1;
        dcif.dmemload = way0[daddr.idx].data[daddr.blkoff];
        next_last_recently_used[daddr.idx] = 1'b0;
        if (both_hit && new_access) next_hit_count = hit_count + 1;

      end else if (dcif.dmemREN && hit_way1) begin
        dcif.dhit = 1'b1;
        dcif.dmemload = way1[daddr.idx].data[daddr.blkoff];
        next_last_recently_used[daddr.idx] = 1'b1;
        if (both_hit && new_access) next_hit_count = hit_count + 1;

      end else if (dcif.dmemWEN && hit_way0) begin
        dcif.dhit = 1'b1;
        way0_write.dirty = 1'b1;
        way0_write.data[daddr.blkoff] = dcif.dmemstore;
        next_last_recently_used[daddr.idx] = 1'b0;
        if (both_hit && new_access) next_hit_count = hit_count + 1;

      end else if (dcif.dmemWEN && hit_way1) begin
        dcif.dhit = 1'b1;
        way1_write.dirty = 1'b1;
        way1_write.data[daddr.blkoff] = dcif.dmemstore;
        next_last_recently_used[daddr.idx] = 1'b1;
        if (both_hit && new_access) next_hit_count = hit_count + 1;
      end

      if (next_hit_count > 32'h7FFF_FFFF) begin
        next_hit_count = '0;
      end
    end

    // writeback both words of the victim line
    WB0: if (m_v_valid && m_v_dirty) begin
      cif.dWEN = 1'b1;
      if (m_victim_is_way0) begin
        cif.daddr = {way0[m_idx].tag, m_idx, 3'b000};
        cif.dstore = way0[m_idx].data[0];
      end else begin
        cif.daddr = {way1[m_idx].tag, m_idx, 3'b000};
        cif.dstore = way1[m_idx].data[0];
      end
    end

    WB1: if (m_v_valid && m_v_dirty) begin
      cif.dWEN = 1'b1;
      if (m_victim_is_way0) begin
        cif.daddr = {way0[m_idx].tag, m_idx, 3'b100};
        cif.dstore = way0[m_idx].data[1];
      end else begin
        cif.daddr = {way1[m_idx].tag, m_idx, 3'b100};
        cif.dstore = way1[m_idx].data[1];
      end
    end

    // allocate/fill, and if the miss was a store, apply it and mark dirty
    ALL0: begin
      cif.dREN = 1'b1;
      cif.daddr = {m_tag, m_idx, 3'b000};
      if (~cif.dwait) begin
        if (m_victim_is_way0) way0_write.data[0] = cif.dload;
        else way1_write.data[0] = cif.dload;
      end
    end

    ALL1: begin
      cif.dREN = 1'b1;
      cif.daddr = {m_tag, m_idx, 3'b100};
      if (~cif.dwait) begin
        if (m_victim_is_way0) begin
          way0_write.data[1] = cif.dload;
          way0_write.tag = m_tag;
          way0_write.valid = 1'b1;
          if (m_is_store) begin
            way0_write.data[m_blkoff] = m_store_data;
            way0_write.dirty = 1'b1;
          end else begin
            way0_write.dirty = 1'b0;
          end
          next_last_recently_used[m_idx] = 1'b0;
        end else begin
          way1_write.data[1] = cif.dload;
          way1_write.tag = m_tag;
          way1_write.valid = 1'b1;
          if (m_is_store) begin
            way1_write.data[m_blkoff] = m_store_data;
            way1_write.dirty = 1'b1;
          end else begin
            way1_write.dirty = 1'b0;
          end
          next_last_recently_used[m_idx] = 1'b1;
        end
      end
    end

    // flush one way at a time; FLUSH1 returns to FLUSH0 to check the other way
    FLUSH0: begin
      if (way0[idx[2:0]].dirty) begin
        cif.dWEN = 1'b1;
        cif.daddr = {way0[idx[2:0]].tag, idx[2:0], 3'b000};
        cif.dstore = way0[idx[2:0]].data[0];
      end else if (way1[idx[2:0]].dirty) begin
        cif.dWEN = 1'b1;
        cif.daddr = {way1[idx[2:0]].tag, idx[2:0], 3'b000};
        cif.dstore = way1[idx[2:0]].data[0];
      end
    end

    FLUSH1: begin
      cif.dWEN = 1'b1;
      if (flush_way0) begin
        cif.daddr = {way0[idx[2:0]].tag, idx[2:0], 3'b100};
        cif.dstore = way0[idx[2:0]].data[1];
        if (~cif.dwait) way0_write.dirty = 1'b0;
      end else begin
        cif.daddr = {way1[idx[2:0]].tag, idx[2:0], 3'b100};
        cif.dstore = way1[idx[2:0]].data[1];
        if (~cif.dwait) way1_write.dirty = 1'b0;
      end
    end

    HITCNT: begin
      cif.dWEN = 1'b1;
      cif.daddr = 32'h00003100;
      cif.dstore = '0;
    end

    FULLSTOP: dcif.flushed = 1'b1;

    default: ;
  endcase

  // serve-fill lets the CPU complete right after the line is in
  if (serve_fill) begin
    dcif.dhit = 1'b1;
    if (dcif.dmemREN) begin
      if (m_victim_is_way0) dcif.dmemload = way0[m_idx].data[m_blkoff];
      else dcif.dmemload = way1[m_idx].data[m_blkoff];
    end
  end
end

endmodule
