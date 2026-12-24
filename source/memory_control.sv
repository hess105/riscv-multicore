/*
  Eric Villasenor
  evillase@gmail.com

  Snooping bus and RAM arbiter for two cores.

  One transaction runs at a time, so a coherence action is never missed or
  reordered. Data requests go before instruction fetches, and the two cores
  take turns.

    write back:  EVICT, two words to RAM
    miss:        SNOOP, then RAM two words (READ)
                 or, if the other cache holds it Modified, two words from
                 that cache to both RAM and the requester (FLUSH)
    upgrade:     SNOOP (invalidate the other copy), done
*/

`include "cache_control_if.vh"
`include "cpu_types_pkg.vh"

module memory_control (
  input logic CLK,
  input logic nRST,
  cache_control_if.cc ccif
);
  import cpu_types_pkg::*;

  typedef enum logic [2:0] {
    IDLE,
    IFETCH,
    EVICT,
    SNOOP,
    READ,
    FLUSH
  } state_t;

  state_t state, next_state;
  logic owner, next_owner;  // core being served
  logic word, next_word;    // which word of the block
  logic other;              // the core being snooped
  logic ram_done;

  assign other    = !owner;
  assign ram_done = ccif.ramstate == ACCESS;

  logic [1:0] data_req, inst_req;
  always_comb begin
    for (int c = 0; c < 2; c++) begin
      data_req[c] = ccif.dWEN[c] || ccif.dREN[c] || ccif.ccwrite[c];
      inst_req[c] = ccif.iREN[c];
    end
  end

  // Round robin: prefer the core that was not served last
  function automatic logic pick(logic [1:0] req);
    return req[!owner] ? !owner : owner;
  endfunction

  always_ff @(posedge CLK, negedge nRST) begin
    if (!nRST) begin
      state <= IDLE;
      owner <= 1'b0;
      word  <= 1'b0;
    end else begin
      state <= next_state;
      owner <= next_owner;
      word  <= next_word;
    end
  end

  always_comb begin
    next_state = state;
    next_owner = owner;
    next_word  = word;

    ccif.iwait       = '1;
    ccif.dwait       = '1;
    ccif.iload       = {2{ccif.ramload}};
    ccif.dload       = {2{ccif.ramload}};
    ccif.ccwait      = '0;
    ccif.ccinv       = '0;
    ccif.ccsnoopaddr = '0;
    ccif.ramREN      = 1'b0;
    ccif.ramWEN      = 1'b0;
    ccif.ramaddr     = '0;
    ccif.ramstore    = '0;

    case (state)
      IDLE: begin
        next_word = 1'b0;
        if (|data_req) begin
          next_owner = pick(data_req);
          next_state = ccif.dWEN[next_owner] ? EVICT : SNOOP;
        end else if (|inst_req) begin
          next_owner = pick(inst_req);
          next_state = IFETCH;
        end
      end

      IFETCH: begin
        ccif.ramREN       = 1'b1;
        ccif.ramaddr      = ccif.iaddr[owner];
        ccif.iwait[owner] = !ram_done;
        if (ram_done || !ccif.iREN[owner]) next_state = IDLE;
      end

      EVICT: begin
        ccif.ramWEN       = 1'b1;
        ccif.ramaddr      = ccif.daddr[owner];
        ccif.ramstore     = ccif.dstore[owner];
        ccif.dwait[owner] = !ram_done;
        if (ram_done) begin
          next_word  = 1'b1;
          next_state = word ? IDLE : EVICT;
        end
      end

      SNOOP: begin
        ccif.ccwait[other]      = 1'b1;
        ccif.ccinv[other]       = ccif.ccwrite[owner];
        ccif.ccsnoopaddr[other] = {ccif.daddr[owner][31:3], 3'b000};
        if (ccif.cctrans[other]) begin
          next_state = FLUSH;
        end else if (ccif.dREN[owner]) begin
          next_state = READ;
        end else begin
          ccif.dwait[owner] = 1'b0;  // upgrade done
          next_state = IDLE;
        end
      end

      READ: begin
        ccif.ramREN       = 1'b1;
        ccif.ramaddr      = ccif.daddr[owner];
        ccif.dwait[owner] = !ram_done;
        if (ram_done) begin
          next_word  = 1'b1;
          next_state = word ? IDLE : READ;
        end
      end

      FLUSH: begin
        ccif.ccwait[other]      = 1'b1;
        ccif.ccinv[other]       = ccif.ccwrite[owner];
        ccif.ccsnoopaddr[other] = {ccif.daddr[owner][31:3], word, 2'b00};
        ccif.ramWEN             = 1'b1;
        ccif.ramaddr            = ccif.ccsnoopaddr[other];
        ccif.ramstore           = ccif.dstore[other];
        ccif.dload[owner]       = ccif.dstore[other];
        ccif.dwait              = {2{!ram_done}};
        if (ram_done) begin
          next_word  = 1'b1;
          next_state = word ? IDLE : FLUSH;
        end
      end

      default: next_state = IDLE;
    endcase
  end

endmodule
