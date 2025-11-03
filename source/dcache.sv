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
    caches_if.dcache        cif,
    input  logic            ihit    // <-- remove this line if your current dcache.sv has no ihit port
);

import cpu_types_pkg::*;

// ------------------------------------------------------------
// State, arrays, and context (unchanged from your version)
// ------------------------------------------------------------
state_t state, next_state;

dcache_frame [7:0] way0, way1;
dcache_frame       way0_write, way1_write;

logic [7:0] last_recently_used, next_last_recently_used;

dcachef_t daddr, daddr_l, next_daddr_l;
always_comb daddr = dcachef_t'(dcif.dmemaddr);

// hits / count
logic hit_way0, hit_way1, dhit;
word_t hit_count, next_hit_count;

// flush sweep index
logic [3:0] idx, next_idx;
logic       flush_way0, next_flush_way0;

// victim for NEW miss (combinational)
logic victim_is_way0_c, v_valid_c, v_dirty_c;

// ===== Latched miss context (frozen across WB*/ALL*) =====
logic [2:0]        m_idx,  next_m_idx;
logic [DTAG_W-1:0] m_tag,  next_m_tag;
logic              m_victim_is_way0, next_m_victim_is_way0;
logic              m_v_valid,        next_m_v_valid;
logic              m_v_dirty,        next_m_v_dirty;
// store-miss write-allocate latch
logic              m_is_store,       next_m_is_store;
word_t             m_store_data,     next_m_store_data;
logic              m_blkoff,         next_m_blkoff; // 0/1 within block

// NEW: one-cycle pulse to serve completed fill to CPU
logic serve_fill, next_serve_fill;

// write index mux
logic [2:0] widx;
always_comb begin
  unique case (state)
    FLUSH0, FLUSH1:       widx = idx[2:0];
    WB0, WB1, ALL0, ALL1: widx = m_idx;
    default:              widx = daddr.idx;
  endcase
end

assign hit_way0 = (way0[daddr.idx].valid && (way0[daddr.idx].tag == daddr.tag));
assign hit_way1 = (way1[daddr.idx].valid && (way1[daddr.idx].tag == daddr.tag));
assign dhit     = hit_way0 || hit_way1;

always_comb begin
  victim_is_way0_c = ~last_recently_used[daddr.idx];
  v_valid_c        = victim_is_way0_c ? way0[daddr.idx].valid : way1[daddr.idx].valid;
  v_dirty_c        = victim_is_way0_c ? way0[daddr.idx].dirty : way1[daddr.idx].dirty;
end

// ------------------------------------------------------------
// Sequential
// ------------------------------------------------------------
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
    hit_count  <= next_hit_count;
    state      <= next_state;
    last_recently_used <= next_last_recently_used;
    idx        <= next_idx; flush_way0 <= next_flush_way0;

    m_idx      <= next_m_idx;     m_tag    <= next_m_tag;
    m_victim_is_way0 <= next_m_victim_is_way0;
    m_v_valid  <= next_m_v_valid; m_v_dirty <= next_m_v_dirty;
    m_is_store <= next_m_is_store;
    m_store_data <= next_m_store_data;
    m_blkoff <= next_m_blkoff;
    daddr_l <= next_daddr_l;

    serve_fill <= next_serve_fill;
  end
end

// ------------------------------------------------------------
// Next-state + miss context capture
// ------------------------------------------------------------
always_comb begin
  next_state            = state;
  next_idx              = idx;
  next_flush_way0       = flush_way0;

  next_m_idx            = m_idx;
  next_m_tag            = m_tag;
  next_m_victim_is_way0 = m_victim_is_way0;
  next_m_v_valid        = m_v_valid;
  next_m_v_dirty        = m_v_dirty;
  next_m_is_store       = m_is_store;
  next_m_store_data     = m_store_data;
  next_m_blkoff         = m_blkoff;

  next_serve_fill       = 1'b0;  // default

  unique case (state)
    COMPARE: begin
      if (dcif.halt) begin
        next_idx   = '0;
        next_state = FLUSH0;

      end else if (~dhit && v_valid_c && v_dirty_c && (dcif.dmemREN || dcif.dmemWEN)) begin
        next_m_idx            = daddr.idx;
        next_m_tag            = daddr.tag;
        next_m_victim_is_way0 = victim_is_way0_c;
        next_m_v_valid        = v_valid_c;
        next_m_v_dirty        = v_dirty_c;
        next_m_is_store       = dcif.dmemWEN;
        next_m_store_data     = dcif.dmemstore;
        next_m_blkoff         = daddr.blkoff[0];
        next_state            = WB0;

      end else if (~dhit && (dcif.dmemREN || dcif.dmemWEN)) begin
        next_m_idx            = daddr.idx;
        next_m_tag            = daddr.tag;
        next_m_victim_is_way0 = victim_is_way0_c;
        next_m_v_valid        = v_valid_c;
        next_m_v_dirty        = v_dirty_c;
        next_m_is_store       = dcif.dmemWEN;
        next_m_store_data     = dcif.dmemstore;
        next_m_blkoff         = daddr.blkoff[0];
        next_state            = ALL0;
      end
    end

    WB0:  if (~cif.dwait) next_state = WB1;
    WB1:  if (~cif.dwait) next_state = ALL0;

    ALL0: if (~cif.dwait) next_state = ALL1;
    ALL1: if (~cif.dwait) begin
      next_state = COMPARE;
      // NEW: flag that the miss has been fully refilled so CPU can complete now
      next_serve_fill = 1'b1;
    end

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

    FLUSH1: if (~cif.dwait) begin
      next_idx   = idx + 1;
      next_state = FLUSH0;
    end

    HITCNT: if (~cif.dwait) next_state = FULLSTOP;

    default: ;
  endcase
end

// ------------------------------------------------------------
// Outputs / write data
// ------------------------------------------------------------
logic new_access;
logic both_hit;

always_comb begin
  // defaults at selected write index
  way0_write.valid   = way0[widx].valid;
  way0_write.dirty   = way0[widx].dirty;
  way0_write.tag     = way0[widx].tag;
  way0_write.data[0] = way0[widx].data[0];
  way0_write.data[1] = way0[widx].data[1];

  way1_write.valid   = way1[widx].valid;
  way1_write.dirty   = way1[widx].dirty;
  way1_write.tag     = way1[widx].tag;
  way1_write.data[0] = way1[widx].data[0];
  way1_write.data[1] = way1[widx].data[1];

  dcif.dhit      = 1'b0;
  dcif.dmemload  = '0;
  dcif.flushed   = 1'b0;

  cif.dWEN  = 1'b0;
  cif.dREN  = 1'b0;
  cif.daddr = '0;
  cif.dstore= '0;

  next_hit_count = hit_count;
  next_last_recently_used = last_recently_used;

  next_daddr_l = daddr;

  unique case (state)
    // Count hits in COMPARE (loads and stores)
    COMPARE: begin
      next_daddr_l = daddr;

      new_access = (daddr != daddr_l);
      both_hit   = (dcif.dmemREN || dcif.dmemWEN) && dhit
                   // If you don't actually have ihit wired, remove the '&& ihit'
                   && ihit;

      if (dcif.dmemREN && hit_way0) begin
        dcif.dhit     = 1'b1;
        dcif.dmemload = way0[daddr.idx].data[daddr.blkoff];
        next_last_recently_used[daddr.idx] = 1'b0;
        if (both_hit && new_access) next_hit_count = hit_count + 1;

      end else if (dcif.dmemREN && hit_way1) begin
        dcif.dhit     = 1'b1;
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

    // WB: only if victim valid & dirty
    WB0: if (m_v_valid && m_v_dirty) begin
      cif.dWEN = 1'b1;
      if (m_victim_is_way0) begin
        cif.daddr  = {way0[m_idx].tag, m_idx, 3'b000};
        cif.dstore =  way0[m_idx].data[0];
      end else begin
        cif.daddr  = {way1[m_idx].tag, m_idx, 3'b000};
        cif.dstore =  way1[m_idx].data[0];
      end
    end

    WB1: if (m_v_valid && m_v_dirty) begin
      cif.dWEN = 1'b1;
      if (m_victim_is_way0) begin
        cif.daddr  = {way0[m_idx].tag, m_idx, 3'b100};
        cif.dstore =  way0[m_idx].data[1];
      end else begin
        cif.daddr  = {way1[m_idx].tag, m_idx, 3'b100};
        cif.dstore =  way1[m_idx].data[1];
      end
    end

    // Allocate/fill using latched context; apply store on store-miss
    ALL0: begin
      cif.dREN  = 1'b1;
      cif.daddr = {m_tag, m_idx, 3'b000};
      if (~cif.dwait) begin
        if (m_victim_is_way0)  way0_write.data[0] = cif.dload;
        else                   way1_write.data[0] = cif.dload;
      end
    end

    ALL1: begin
      cif.dREN  = 1'b1;
      cif.daddr = {m_tag, m_idx, 3'b100};
      if (~cif.dwait) begin
        if (m_victim_is_way0) begin
          way0_write.data[1] = cif.dload;
          way0_write.tag     = m_tag;
          way0_write.valid   = 1'b1;
          if (m_is_store) begin
            way0_write.data[m_blkoff] = m_store_data;
            way0_write.dirty          = 1'b1;
          end else begin
            way0_write.dirty          = 1'b0;
          end
          next_last_recently_used[m_idx] = 1'b0;
        end else begin
          way1_write.data[1] = cif.dload;
          way1_write.tag     = m_tag;
          way1_write.valid   = 1'b1;
          if (m_is_store) begin
            way1_write.data[m_blkoff] = m_store_data;
            way1_write.dirty          = 1'b1;
          end else begin
            way1_write.dirty          = 1'b0;
          end
          next_last_recently_used[m_idx] = 1'b1;
        end
        // NOTE: next_serve_fill gets asserted in next-state block (ALL1)
      end
    end

    // sweep dirty
    FLUSH0: begin
      if (way0[idx[2:0]].dirty) begin
        cif.dWEN  = 1'b1;
        cif.daddr = {way0[idx[2:0]].tag, idx[2:0], 3'b000};
        cif.dstore=  way0[idx[2:0]].data[0];
      end else if (way1[idx[2:0]].dirty) begin
        cif.dWEN  = 1'b1;
        cif.daddr = {way1[idx[2:0]].tag, idx[2:0], 3'b000};
        cif.dstore=  way1[idx[2:0]].data[0];
      end
    end

    FLUSH1: begin
      cif.dWEN = 1'b1;
      if (flush_way0) begin
        cif.daddr  = {way0[idx[2:0]].tag, idx[2:0], 3'b100};
        cif.dstore =  way0[idx[2:0]].data[1];
        if (~cif.dwait) way0_write.dirty = 1'b0;
      end else begin
        cif.daddr  = {way1[idx[2:0]].tag, idx[2:0], 3'b100};
        cif.dstore =  way1[idx[2:0]].data[1];
        if (~cif.dwait) way1_write.dirty = 1'b0;
      end
    end

    HITCNT: begin
      cif.dWEN  = 1'b1;
      cif.daddr = 32'h00003100;
      cif.dstore= '0;//hit_count;
    end

    FULLSTOP: dcif.flushed = 1'b1;

    default: ;
  endcase

  // --------------------------------------------------------
  // Serve the just-filled request (one-cycle pulse)
  // This releases the core's stall immediately on refill.
  // --------------------------------------------------------
  if (serve_fill) begin
    dcif.dhit = 1'b1;
    if (dcif.dmemREN) begin
      if (m_victim_is_way0)  dcif.dmemload = way0[m_idx].data[m_blkoff];
      else                   dcif.dmemload = way1[m_idx].data[m_blkoff];
    end
  end
end

endmodule
