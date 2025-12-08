`include "caches_if.vh"
`include "cpu_types_pkg.vh"

module dcache (
  input  logic CLK,
  input  logic nRST,
  datapath_cache_if.cache dcif,
  caches_if.dcache cif,
  input  logic ihit,
  output logic dhit
);

  typedef enum logic [3:0]{ 
    IDLE,
    COMPARE,
    WB0,
    WB1,
    ALL0,
    ALL1,
    FLUSH0,
    FLUSH1,
    HITCNT,
    FULLSTOP,
    SNOOPCHECK,
    SNOOPWB0,
    SNOOPWB1
  } state_t;

  import cpu_types_pkg::*;

  state_t state;
  state_t next_state;

  dcache_frame [7:0] way0;
  dcache_frame [7:0] way1;
  dcache_frame way0_write;
  dcache_frame way1_write;

  logic [7:0] last_recently_used;
  logic [7:0] next_last_recently_used;

  // Combinational view of incoming CPU address
  dcachef_t daddr;
  always_comb daddr = dcachef_t'(dcif.dmemaddr);

  // Latched request address used in COMPARE
  dcachef_t req_addr, next_req_addr;
  
  // [CRITICAL FIX 1] Explicit Bit Slicing for Block Offset
  // We use bit 2 directly to avoid struct packing ambiguity
  logic req_blkoff;
  always_comb req_blkoff = req_addr[2];

  dcachef_t daddr_l;
  dcachef_t next_daddr_l;

  logic hit_way0;
  logic hit_way1;
  word_t hit_count;
  word_t next_hit_count;

  logic [3:0] idx;
  logic [1:0] jdx;
  logic [3:0] next_idx;
  logic [2:0] next_jdx;
  logic flush_way0;
  logic next_flush_way0;

  logic victim_is_way0;
  logic v_valid;
  logic v_dirty;

  logic [2:0] m_idx;
  logic [2:0] next_m_idx;
  logic [DTAG_W-1:0] m_tag;
  logic [DTAG_W-1:0] next_m_tag;
  logic m_victim_is_way0;
  logic next_m_victim_is_way0;
  logic m_v_valid;
  logic next_m_v_valid;
  logic m_v_dirty;
  logic next_m_v_dirty;
  logic m_is_store;
  logic next_m_is_store;
  word_t m_store_data;
  word_t next_m_store_data;
  logic m_blkoff;
  logic next_m_blkoff;

  logic serve_fill;
  logic next_serve_fill;

  logic [2:0] widx;

  dcachef_t snoop_addr;
  always_comb snoop_addr = dcachef_t'(cif.ccsnoopaddr);

  logic snoop_hit_way0;
  logic snoop_hit_way1;

  logic snoop_victim_is_way0;
  logic next_snoop_victim_is_way0;
  logic snoop_do_inval;
  logic next_snoop_do_inval;

  dcachef_t link_addr, next_link_addr;
  logic link_valid, next_link_valid;

  // ------------------------------------------------------------
  // Index selection for write port
  // ------------------------------------------------------------

  always_comb begin
    unique case (state)
      FLUSH0: widx = idx[2:0];
      FLUSH1: widx = idx[2:0];
      WB0: widx = m_idx;
      WB1: widx = m_idx;
      ALL0: widx = m_idx;
      ALL1: widx = m_idx;
      SNOOPCHECK: widx = snoop_addr.idx;
      SNOOPWB0: widx = snoop_addr.idx;
      SNOOPWB1: widx = snoop_addr.idx;
      default: begin
        if (state == COMPARE) begin
          widx = req_addr.idx;
        end else begin
          widx = daddr.idx;
        end
      end
    endcase
  end

  assign hit_way0 = way0[req_addr.idx].valid && (way0[req_addr.idx].tag == req_addr.tag);
  assign hit_way1 = way1[req_addr.idx].valid && (way1[req_addr.idx].tag == req_addr.tag);
  assign dhit = hit_way0 || hit_way1;

  assign snoop_hit_way0 = way0[snoop_addr.idx].valid && (way0[snoop_addr.idx].tag == snoop_addr.tag);
  assign snoop_hit_way1 = way1[snoop_addr.idx].valid && (way1[snoop_addr.idx].tag == snoop_addr.tag);

  always_comb begin
    if (last_recently_used[req_addr.idx] == 1'b0) begin
      victim_is_way0 = 1'b0; 
      v_valid = way1[req_addr.idx].valid;
      v_dirty = way1[req_addr.idx].dirty;
    end
    else begin
      victim_is_way0 = 1'b1;
      v_valid = way0[req_addr.idx].valid;
      v_dirty = way0[req_addr.idx].dirty;
    end
  end

  // ------------------------------------------------------------
  // Register Block
  // ------------------------------------------------------------

  always_ff @(posedge CLK, negedge nRST) begin
    if (~nRST) begin
      way0 <= '0;
      way1 <= '0;
      hit_count <= '0;
      state <= IDLE;
      last_recently_used <= '1;
      idx <= '0;
      jdx <= '0;
      flush_way0 <= 1'b0;

      m_idx <= '0;
      m_tag <= '0;
      m_victim_is_way0 <= 1'b0;
      m_v_valid <= 1'b0;
      m_v_dirty <= 1'b0;
      m_is_store <= 1'b0;
      m_store_data <= '0;
      m_blkoff <= 1'b0;
      daddr_l <= '0;

      serve_fill <= 1'b0;

      snoop_victim_is_way0 <= 1'b0;
      snoop_do_inval <= 1'b0;

      link_addr <= '0;
      link_valid <= 1'b0;

      req_addr <= '0;
    end
    else begin
      way0[widx] <= way0_write;
      way1[widx] <= way1_write;
      hit_count <= next_hit_count;
      state <= next_state;
      last_recently_used <= next_last_recently_used;
      idx <= next_idx;
      jdx <= next_jdx;
      flush_way0 <= next_flush_way0;

      m_idx <= next_m_idx;
      m_tag <= next_m_tag;
      m_victim_is_way0 <= next_m_victim_is_way0;
      m_v_valid <= next_m_v_valid;
      m_v_dirty <= next_m_v_dirty;
      m_is_store <= next_m_is_store;
      m_store_data <= next_m_store_data;
      m_blkoff <= next_m_blkoff;
      daddr_l <= next_daddr_l;

      serve_fill <= next_serve_fill;

      snoop_victim_is_way0 <= next_snoop_victim_is_way0;
      snoop_do_inval <= next_snoop_do_inval;

      link_addr <= next_link_addr;
      link_valid <= next_link_valid;

      req_addr <= next_req_addr;
    end
  end

  // ------------------------------------------------------------
  // Next State Logic
  // ------------------------------------------------------------

  always_comb begin
    next_state = state;
    next_idx = idx;
    next_jdx = jdx;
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

    next_snoop_victim_is_way0 = snoop_victim_is_way0;
    next_snoop_do_inval = snoop_do_inval;

    unique case (state)
      IDLE: begin
        if (dcif.halt) begin
          next_idx = '0;
          next_state = FLUSH0;
        end else if (cif.ccwait || cif.ccinv) begin
          next_state = SNOOPCHECK;
        end else if (dcif.dmemREN || dcif.dmemWEN) begin
          if (serve_fill) begin
            next_state = IDLE;
          end else begin
            next_state = COMPARE;
          end
        end
      end

      COMPARE: begin
        next_state = IDLE;

        if (dcif.halt) begin
          next_idx = '0;
          next_state = FLUSH0;
        end else if (cif.ccwait || cif.ccinv) begin
          next_state = SNOOPCHECK;
        end else if (~dhit && v_valid && v_dirty && (dcif.dmemREN || dcif.dmemWEN)) begin
          next_m_idx = req_addr.idx;
          next_m_tag = req_addr.tag;
          next_m_victim_is_way0 = victim_is_way0;
          next_m_v_valid = v_valid;
          next_m_v_dirty = v_dirty;
          next_m_is_store = dcif.dmemWEN;
          next_m_store_data = dcif.dmemstore;
          next_m_blkoff = req_blkoff; // Use explicit bit
          next_state = WB0;
        end else if (~dhit && (dcif.dmemREN || dcif.dmemWEN)) begin
          next_m_idx = req_addr.idx;
          next_m_tag = req_addr.tag;
          next_m_victim_is_way0 = victim_is_way0;
          next_m_v_valid = v_valid;
          next_m_v_dirty = v_dirty;
          next_m_is_store = dcif.dmemWEN;
          next_m_store_data = dcif.dmemstore;
          next_m_blkoff = req_blkoff; // Use explicit bit
          next_state = ALL0;
        end
      end

      WB0: begin
        if (~cif.dwait) next_state = WB1;
      end

      WB1: begin
        if (~cif.dwait) next_state = ALL0;
      end

      ALL0: begin
        if (~cif.dwait) next_state = ALL1;
      end

      ALL1: begin
        if (~cif.dwait) begin
          next_state = IDLE;
          next_serve_fill = 1'b1;
        end
      end

      FLUSH0: begin
        next_state = FLUSH0;
        next_idx   = idx;
        next_jdx   = jdx;
        if ((jdx == 1'b0 && way0[idx[2:0]].dirty) || (jdx == 1'b1 && way1[idx[2:0]].dirty)) begin
          if (!cif.dwait) begin
            next_state = FLUSH1;
          end
        end else begin
          next_state = FLUSH1;
        end
      end

      FLUSH1: begin
        next_state = FLUSH1;
        next_idx = idx;
        next_jdx = jdx;
        if ((jdx == 1'b0 && way0[idx[2:0]].dirty) || (jdx == 1'b1 && way1[idx[2:0]].dirty)) begin
          if (!cif.dwait) begin
            if (idx == 4'd7) begin
              if (jdx == 1'b0) begin
                next_jdx   = 1'b1;
                next_idx   = 4'd0;
                next_state = FLUSH0;
              end else begin
                next_state = FULLSTOP;
              end
            end else begin
              next_idx   = idx + 4'd1;
              next_state = FLUSH0;
            end
          end
        end else begin
          if (idx == 4'd7) begin
            if (jdx == 1'b0) begin
              next_jdx   = 1'b1;
              next_idx   = 4'd0;
              next_state = FLUSH0;
            end else begin
              next_state = FULLSTOP;
            end
          end else begin
            next_idx   = idx + 4'd1;
            next_state = FLUSH0;
          end
        end
      end

      HITCNT: begin
        if (~cif.dwait) next_state = FULLSTOP;
      end

      FULLSTOP: begin
        next_state = FULLSTOP;
      end

      SNOOPCHECK: begin
        if (snoop_hit_way0 || snoop_hit_way1) begin
          next_snoop_victim_is_way0 = snoop_hit_way0;
          next_snoop_do_inval = cif.ccinv;
          if ((snoop_hit_way0 && way0[snoop_addr.idx].dirty) || (snoop_hit_way1 && way1[snoop_addr.idx].dirty)) begin
            next_state = SNOOPWB0;
          end else begin
            next_state = IDLE;
          end
        end else begin
          next_state = IDLE;
        end
      end

      SNOOPWB0: begin
        if (~cif.dwait) next_state = SNOOPWB1;
      end

      SNOOPWB1: begin
        if (~cif.dwait) next_state = IDLE;
      end

      default: begin end
    endcase
  end

  // ------------------------------------------------------------
  // Outputs and write logic
  // ------------------------------------------------------------

  logic new_access;
  logic both_hit;
  logic addr_matches_link;

  always_comb begin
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

    cif.ccwrite = 1'b0;
    cif.cctrans = 1'b0;

    next_hit_count = hit_count;
    next_last_recently_used = last_recently_used;
    next_daddr_l  = daddr_l;
    next_req_addr = req_addr;

    next_link_addr  = link_addr;
    next_link_valid = link_valid;

    unique case (state)
      IDLE: begin
        // Only latch if we are NOT serving a fill, otherwise we latch stale addr
        //if ((dcif.dmemREN || dcif.dmemWEN) && !serve_fill) begin

        // corrected: Always latch the address presented by the cpu in IDLE.
        // If serve_fill is high, dhit is high, so the CPU presents the NEXT address.
        if (dcif.dmemREN || dcif.dmemWEN) begin
          next_req_addr = dcachef_t'(dcif.dmemaddr);
        end
      end

      COMPARE: begin
        new_access = (req_addr != daddr_l);
        both_hit = (dcif.dmemREN || dcif.dmemWEN) && dhit && ihit;
        next_daddr_l = req_addr;

        // Explicit bit usage for link check
        addr_matches_link = link_valid && (link_addr.tag == req_addr.tag) && (link_addr.idx == req_addr.idx) && (link_addr[2]  == req_blkoff);

        if (dcif.dmemREN && hit_way0) begin
          dcif.dhit = 1'b1;
          dcif.dmemload  = way0[req_addr.idx].data[req_blkoff];
          next_last_recently_used[req_addr.idx] = 1'b0;
          if (dcif.datomic) begin
            next_link_addr  = req_addr;
            next_link_valid = 1'b1;
          end
          if (both_hit && new_access) next_hit_count = hit_count + 1;
        end
        else if (dcif.dmemREN && hit_way1) begin
          dcif.dhit = 1'b1;
          dcif.dmemload = way1[req_addr.idx].data[req_blkoff];
          next_last_recently_used[req_addr.idx] = 1'b1;
          if (dcif.datomic) begin
            next_link_addr = req_addr;
            next_link_valid = 1'b1;
          end
          if (both_hit && new_access) begin
            next_hit_count = hit_count + 1;
          end
        end

        else if (dcif.dmemWEN && hit_way0) begin
          if (dcif.datomic) begin
            if (!addr_matches_link) begin
              dcif.dhit = 1'b1;
              dcif.dmemload = 32'd1;
              // next_link_valid = 1'b0;
            end
            else begin
              dcif.dhit = 1'b1;
              dcif.dmemload = 32'd0;
              next_link_valid = 1'b0;
              next_link_addr = '0;
              if (!way0[req_addr.idx].dirty) begin
                cif.cctrans = 1'b1;
                cif.ccwrite = 1'b1;
                cif.daddr = {way0[req_addr.idx].tag, req_addr.idx, 3'b000};
              end
              way0_write.dirty = 1'b1;
              way0_write.data[req_blkoff] = dcif.dmemstore;
              next_last_recently_used[req_addr.idx] = 1'b0;
              if (both_hit && new_access) begin
                next_hit_count = hit_count + 1;
              end
            end
          end
          else begin
            dcif.dhit = 1'b1;
            if (addr_matches_link) begin
              next_link_valid = 1'b0;
            end
            if (!way0[req_addr.idx].dirty) begin
              cif.cctrans = 1'b1;
              cif.ccwrite = 1'b1;
              cif.daddr = {way0[req_addr.idx].tag, req_addr.idx, 3'b000};
            end
            way0_write.dirty = 1'b1;
            way0_write.data[req_blkoff] = dcif.dmemstore;
            next_last_recently_used[req_addr.idx] = 1'b0;
            if (both_hit && new_access) begin
              next_hit_count = hit_count + 1;
            end
          end
        end
        else if (dcif.dmemWEN && hit_way1) begin
          if (dcif.datomic) begin
            if (!addr_matches_link) begin
              dcif.dhit = 1'b1;
              dcif.dmemload = 32'd1;
              // next_link_valid = 1'b0;
            end
            else begin
              dcif.dhit = 1'b1;
              dcif.dmemload = 32'd0;
              next_link_valid = 1'b0;
              next_link_addr = '0;
              if (!way1[req_addr.idx].dirty) begin
                cif.cctrans = 1'b1;
                cif.ccwrite = 1'b1;
                cif.daddr = {way1[req_addr.idx].tag, req_addr.idx, 3'b000};
              end
              way1_write.dirty = 1'b1;
              way1_write.data[req_blkoff] = dcif.dmemstore;
              next_last_recently_used[req_addr.idx] = 1'b1;
              if (both_hit && new_access) begin
                next_hit_count = hit_count + 1;
              end
            end
          end
          else begin
            dcif.dhit = 1'b1;
            if (addr_matches_link) begin
              next_link_valid = 1'b0;
            end
            if (!way1[req_addr.idx].dirty) begin
              cif.cctrans = 1'b1;
              cif.ccwrite = 1'b1;
              cif.daddr = {way1[req_addr.idx].tag, req_addr.idx, 3'b000};
            end
            way1_write.dirty = 1'b1;
            way1_write.data[req_blkoff] = dcif.dmemstore;
            next_last_recently_used[req_addr.idx] = 1'b1;
            if (both_hit && new_access) begin
              next_hit_count = hit_count + 1;
            end
          end
        end

        if (next_hit_count > 32'h7FFF_FFFF) begin
          next_hit_count = '0;
        end
      end

      WB0: begin
        if (m_v_valid && m_v_dirty) begin
          cif.dWEN    = 1'b1;
          cif.cctrans = 1'b1;
          cif.ccwrite = 1'b1;
          if (m_victim_is_way0) begin
            cif.daddr  = {way0[m_idx].tag, m_idx, 3'b000};
            cif.dstore = way0[m_idx].data[0];
          end
          else begin
            cif.daddr  = {way1[m_idx].tag, m_idx, 3'b000};
            cif.dstore = way1[m_idx].data[0];
          end
        end
      end

      WB1: begin
        if (m_v_valid && m_v_dirty) begin
          cif.dWEN    = 1'b1;
          cif.cctrans = 1'b1;
          cif.ccwrite = 1'b1;
          if (m_victim_is_way0) begin
            cif.daddr = {way0[m_idx].tag, m_idx, 3'b100};
            cif.dstore = way0[m_idx].data[1];
            if (~cif.dwait) begin
              way0_write.dirty = 1'b0;
            end
          end
          else begin
            cif.daddr = {way1[m_idx].tag, m_idx, 3'b100};
            cif.dstore = way1[m_idx].data[1];
            if (~cif.dwait) begin
              way1_write.dirty = 1'b0;
            end
          end
        end
      end

      ALL0: begin
        cif.dREN = 1'b1;
        cif.cctrans = 1'b1;
        cif.daddr = {m_tag, m_idx, 3'b000};
        if (m_is_store) begin
          cif.ccwrite = 1'b1; // Request Read Exclusive (Invalidate others)
        end
        if (~cif.dwait) begin
          if (m_victim_is_way0) begin
            way0_write.data[0] = cif.dload;
          end else begin
            way1_write.data[0] = cif.dload;
          end
        end
      end

      ALL1: begin
        cif.dREN = 1'b1;
        cif.cctrans = 1'b1;
        cif.daddr = {m_tag, m_idx, 3'b100};

        if (m_is_store) begin
          cif.ccwrite = 1'b1;
        end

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

      FLUSH0: begin
        cif.dWEN = 1'b0; cif.cctrans = 1'b0; cif.ccwrite = 1'b0;
        if ((jdx == 1'b0 && way0[idx[2:0]].dirty) || (jdx == 1'b1 && way1[idx[2:0]].dirty)) begin
          cif.dWEN = 1'b1;
          cif.cctrans = 1'b1;
          cif.ccwrite = 1'b1;
          if (jdx == 1'b0) begin
            cif.daddr = {way0[idx[2:0]].tag, idx[2:0], 3'b000};
            cif.dstore = way0[idx[2:0]].data[0];
          end else begin
            cif.daddr = {way1[idx[2:0]].tag, idx[2:0], 3'b000};
            cif.dstore = way1[idx[2:0]].data[0];
          end
        end
      end

      FLUSH1: begin
        cif.dWEN = 1'b0; cif.cctrans = 1'b0; cif.ccwrite = 1'b0;
        if ((jdx == 1'b0 && way0[idx[2:0]].dirty) || (jdx == 1'b1 && way1[idx[2:0]].dirty)) begin
          cif.dWEN = 1'b1;
          cif.cctrans = 1'b1;
          cif.ccwrite = 1'b1;
          if (jdx == 1'b0) begin
            cif.daddr = {way0[idx[2:0]].tag, idx[2:0], 3'b100};
            cif.dstore = way0[idx[2:0]].data[1];
            if (!cif.dwait) way0_write.dirty = 1'b0;
          end else begin
            cif.daddr = {way1[idx[2:0]].tag, idx[2:0], 3'b100};
            cif.dstore = way1[idx[2:0]].data[1];
            if (!cif.dwait) way1_write.dirty = 1'b0;
          end
        end
      end

      HITCNT: begin
        cif.dWEN = 1'b1; 
        cif.cctrans = 1'b1; 
        cif.ccwrite = 1'b1;
        cif.daddr = 32'h00003100; 
        cif.dstore = hit_count;
      end

      FULLSTOP: begin
        dcif.flushed = 1'b1;
      end

      SNOOPCHECK: begin
        cif.cctrans = 1'b1;
        if (cif.ccinv && link_valid && (snoop_addr.tag == link_addr.tag) && (snoop_addr.idx == link_addr.idx) && (snoop_addr.blkoff == link_addr.blkoff)) begin
          next_link_valid = 1'b0;
        end
        if (snoop_hit_way0 || snoop_hit_way1) begin
          if (cif.ccinv) begin
            if (!((snoop_hit_way0 && way0[snoop_addr.idx].dirty) || (snoop_hit_way1 && way1[snoop_addr.idx].dirty))) begin
              if (snoop_hit_way0) begin 
                way0_write.valid = 1'b0; 
                way0_write.dirty = 1'b0; 
              end else begin 
                way1_write.valid = 1'b0; 
                way1_write.dirty = 1'b0; 
              end
            end
          end
        end
      end

      SNOOPWB0: begin
        cif.dWEN = 1'b1; cif.cctrans = 1'b1; cif.ccwrite = 1'b1;
        if (snoop_victim_is_way0) begin
          cif.daddr = {way0[snoop_addr.idx].tag, snoop_addr.idx, 3'b000};
          cif.dstore = way0[snoop_addr.idx].data[0];
        end else begin
          cif.daddr = {way1[snoop_addr.idx].tag, snoop_addr.idx, 3'b000};
          cif.dstore = way1[snoop_addr.idx].data[0];
        end
      end

      SNOOPWB1: begin
        cif.dWEN = 1'b1; cif.cctrans = 1'b1; cif.ccwrite = 1'b1;
        if (snoop_victim_is_way0) begin
          cif.daddr = {way0[snoop_addr.idx].tag, snoop_addr.idx, 3'b100};
          cif.dstore = way0[snoop_addr.idx].data[1];
          if (~cif.dwait) begin
            if (snoop_do_inval) way0_write.valid = 1'b0;
            way0_write.dirty = 1'b0;
          end
        end else begin
          cif.daddr = {way1[snoop_addr.idx].tag, snoop_addr.idx, 3'b100};
          cif.dstore = way1[snoop_addr.idx].data[1];
          if (~cif.dwait) begin
            if (snoop_do_inval) way1_write.valid = 1'b0;
            way1_write.dirty = 1'b0;
          end
        end
      end

      default: begin end
    endcase

    // serve-fill lets the CPU complete right after the line is in
    if (serve_fill) begin
      dcif.dhit = 1'b1;
      if (dcif.dmemREN) begin
        if (m_victim_is_way0) dcif.dmemload = way0[m_idx].data[m_blkoff];
        else dcif.dmemload = way1[m_idx].data[m_blkoff];
        
        if (dcif.datomic) begin
          next_link_addr  = req_addr;
          next_link_valid = 1'b1;
        end
      end
    end

  end

endmodule