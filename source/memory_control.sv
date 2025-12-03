/*
  Eric Villasenor
  evillase@gmail.com

  this block is the coherence protocol
  and arbitration for ram
*/

// interface include
`include "cache_control_if.vh"

// memory types
`include "cpu_types_pkg.vh"

module memory_control (
  input  logic        CLK,
  input  logic        nRST,
  cache_control_if.cc ccif,
  input  logic [1:0]  dhit
);
  // type import
  import cpu_types_pkg::*;

  // State Transtion Enum
  typedef enum logic [3:0] {
    IDLE,
    INSTRUCTION,
    WB0,
    WB1,
    ARBITRATE,
    SNOOP,
    CACHE_LW0,
    CACHE_LW1,
    RAM_LW0,
    RAM_LW1
  } state_t;

  state_t state, next_state;
  logic   snoop_target, next_snoop_target;
  logic   cache_request;

  // Wait counter for snoop response
  logic [4:0] snoop_wait, next_snoop_wait;
  
  // [FIX] New flag to remember if the current WB was triggered by a Snoop
  logic servicing_snoop, next_servicing_snoop;

  // Primary Register
  always_ff @(posedge CLK, negedge nRST) begin
    if (~nRST) begin
      state           <= IDLE;
      snoop_target    <= 1'b0;
      snoop_wait      <= '0;
      servicing_snoop <= 1'b0;
    end else begin
      state           <= next_state;
      snoop_target    <= next_snoop_target;
      snoop_wait      <= next_snoop_wait;
      servicing_snoop <= next_servicing_snoop;
    end
  end

  // #################
  // Next State Logic
  // #################
  always_comb begin
    // Defaults
    next_state           = state;
    next_snoop_target    = snoop_target;
    next_snoop_wait      = snoop_wait;
    next_servicing_snoop = servicing_snoop;

    casez (state)
      IDLE: begin
        next_snoop_wait = '0;
        next_servicing_snoop = 1'b0;

        // Writeback has highest priority globally
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          next_state = WB0;
          next_servicing_snoop = 1'b0; // Normal WB, not snoop induced

        // True read misses (dhit == 0) go to ARBITRATE
        end else if ((ccif.dREN[0] && ~dhit[0]) ||
                     (ccif.dREN[1] && ~dhit[1])) begin
          next_state = ARBITRATE;

        // Instruction fetches
        end else if (ccif.iREN[0] || ccif.iREN[1]) begin
          next_state = INSTRUCTION;
        end
      end

      INSTRUCTION: begin
        next_snoop_wait = '0;
        
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          next_state = WB0;
          next_servicing_snoop = 1'b0;
        end else begin
          if (ccif.ramstate == ACCESS) begin
            next_state = IDLE;
          end
        end
      end

      ARBITRATE: begin
        next_snoop_wait = '0;

        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          next_state = WB0;
          next_servicing_snoop = 1'b0;
        end else begin
          if (ccif.dREN[0] || ccif.dREN[1]) begin
            next_state        = SNOOP;
            next_snoop_target = (ccif.dREN[0]) ? 1'b1 : 1'b0;
            next_snoop_wait   = '0; 
          end else begin
            next_state = IDLE;
          end
        end
      end

      SNOOP: begin
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          // [FIX] We found dirty data! Go to WB, but remember we are servicing a snoop.
          next_state           = WB0;
          next_snoop_wait      = '0;
          next_servicing_snoop = 1'b1; 
        end else begin
          if (snoop_wait < 5'd8) begin
            next_snoop_wait = snoop_wait + 1'b1;
            next_state      = SNOOP;
          end else begin
            // Timeout: Clean/Invalid. Go to RAM to service the original request.
            next_snoop_wait = '0;
            next_state      = RAM_LW0;
          end
        end
      end

      // CACHE_LW states (Unused in standard flow but kept for safety)
      CACHE_LW0: begin
        if (ccif.ramstate == ACCESS) begin
          next_state = CACHE_LW1;
        end
      end

      CACHE_LW1: begin
        if (ccif.ramstate == ACCESS) begin
          next_state = IDLE;
        end
      end

      RAM_LW0: begin
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          next_state = WB0;
          next_servicing_snoop = 1'b0;
        end else begin
          if (ccif.ramstate == ACCESS) begin
            next_state = RAM_LW1;
          end
        end
      end

      RAM_LW1: begin
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          next_state = WB0;
          next_servicing_snoop = 1'b0;
        end else begin
          if (ccif.ramstate == ACCESS) begin
            next_state = IDLE;
          end
        end
      end

      WB0: begin
        if (ccif.ramstate == ACCESS) begin
          next_state = WB1;
        end
      end

      WB1: begin
        if (ccif.ramstate == ACCESS) begin
          // [FIX] Decision Point:
          // If this WB was caused by a Snoop, the RAM now has the data Core 0 wants.
          // Jump directly to RAM_LW0 to give Core 0 the data.
          if (servicing_snoop) begin
             next_state = RAM_LW0;
             next_servicing_snoop = 1'b0; // Clear flag
          end else begin
             next_state = IDLE;
          end
        end
      end

      default: begin
        next_state = IDLE;
      end
    endcase
  end

  // ###################
  // State Output Logic
  // ###################

  always_comb begin
    // Defaults
    ccif.iwait = 2'b11;
    ccif.iload = '0;

    ccif.dwait = 2'b11;
    ccif.dload = '0;

    ccif.ramaddr  = '0;
    ccif.ramstore = '0;
    ccif.ramWEN   = 1'b0;
    ccif.ramREN   = 1'b0;

    ccif.ccsnoopaddr = '0;
    ccif.ccwait      = '0;

    ccif.ccinv[0] = 1'b0;
    ccif.ccinv[1] = 1'b0;

    if (ccif.ccwrite[0]) begin
      ccif.ccinv[1]     = 1'b1;
      ccif.ccsnoopaddr  = ccif.daddr[0];
    end
    else if (ccif.ccwrite[1]) begin
      ccif.ccinv[0]     = 1'b1;
      ccif.ccsnoopaddr  = ccif.daddr[1];
    end

    cache_request = 1'b0;

    casez (state)
      IDLE: begin
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          cache_request              = (ccif.dWEN[0]) ? 1'b0 : 1'b1;
          ccif.dwait[cache_request]  = 1'b1;
          ccif.dwait[~cache_request] = 1'b1;

        end else if ((ccif.dREN[0] && ~dhit[0]) ||
                     (ccif.dREN[1] && ~dhit[1])) begin
          cache_request              = (ccif.dREN[0] && ~dhit[0]) ? 1'b0 : 1'b1;
          ccif.dwait[cache_request]  = 1'b1;
          ccif.dwait[~cache_request] = 1'b1;

          ccif.ccwait[(cache_request == 1'b0) ? 1'b1 : 1'b0]      = 1'b1;
          ccif.ccsnoopaddr[(cache_request == 1'b0) ? 1'b1 : 1'b0] = ccif.daddr[cache_request];

        end else if (ccif.iREN[0] || ccif.iREN[1]) begin
          cache_request              = (ccif.iREN[0]) ? 1'b0 : 1'b1;
          ccif.iwait[cache_request]  = 1'b1;
          ccif.iwait[~cache_request] = 1'b1;
        end
      end

      INSTRUCTION: begin
        if (ccif.iREN[0] || ccif.iREN[1]) begin
          cache_request              = (ccif.iREN[0]) ? 1'b0 : 1'b1;
          ccif.iload[cache_request]  = ccif.ramload;
          ccif.iwait[cache_request]  = (ccif.ramstate != ACCESS);
          ccif.iwait[~cache_request] = 1'b1;

          ccif.ramaddr = ccif.iaddr[cache_request];
          ccif.ramREN  = ccif.iREN[cache_request];
        end
      end

      ARBITRATE: begin
        if (ccif.dREN[0] || ccif.dREN[1]) begin
          cache_request              = (ccif.dREN[0]) ? 1'b0 : 1'b1;
          ccif.dwait[cache_request]  = 1'b1;
          ccif.dwait[~cache_request] = 1'b1;
          ccif.ccsnoopaddr[(cache_request == 1'b0) ? 1'b1 : 1'b0] = ccif.daddr[cache_request];
          ccif.ccwait[(cache_request == 1'b0) ? 1'b1 : 1'b0]      = 1'b1;
        end
      end

      SNOOP: begin
        ccif.ccsnoopaddr[snoop_target] = ccif.daddr[~snoop_target];
        ccif.ccwait[snoop_target] = 1'b1;
        ccif.dwait[0] = 1'b1;
        ccif.dwait[1] = 1'b1;
      end

      // CACHE_LW states... (Outputs same as previous)
      CACHE_LW0: begin
        ccif.dwait[snoop_target]   = (ccif.ramstate != ACCESS);
        ccif.dwait[~snoop_target]  = 1'b1;
        ccif.ramaddr               = ccif.daddr[snoop_target];
        ccif.ramstore              = ccif.dstore[snoop_target];
        ccif.ramWEN                = 1'b1;
      end
      CACHE_LW1: begin
        ccif.dwait[snoop_target]   = (ccif.ramstate != ACCESS);
        ccif.dwait[~snoop_target]  = 1'b1;
        ccif.ramaddr               = ccif.daddr[snoop_target];
        ccif.ramstore              = ccif.dstore[snoop_target];
        ccif.ramWEN                = 1'b1;
      end

      RAM_LW0: begin
        // The requester is NOT the snoop target. It's the other one.
        ccif.dwait[~snoop_target]  = (ccif.ramstate != ACCESS);
        ccif.dwait[snoop_target]   = 1'b1;
        ccif.dload[~snoop_target]  = ccif.ramload;
        ccif.ramaddr               = ccif.daddr[~snoop_target];
        ccif.ramREN                = ccif.dREN[~snoop_target];
      end

      RAM_LW1: begin
        ccif.dwait[~snoop_target]  = (ccif.ramstate != ACCESS);
        ccif.dwait[snoop_target]   = 1'b1;
        ccif.dload[~snoop_target]  = ccif.ramload;
        ccif.ramaddr               = ccif.daddr[~snoop_target];
        ccif.ramREN                = ccif.dREN[~snoop_target];
      end

      WB0: begin
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          cache_request              = (ccif.dWEN[0]) ? 1'b0 : 1'b1;
          ccif.ramaddr               = ccif.daddr[cache_request];
          ccif.ramWEN                = ccif.dWEN[cache_request];
          ccif.ramstore              = ccif.dstore[cache_request];
          ccif.dwait[cache_request]  = (ccif.ramstate != ACCESS);
          ccif.dwait[~cache_request] = 1'b1;
        end
      end

      WB1: begin
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          cache_request              = (ccif.dWEN[0]) ? 1'b0 : 1'b1;
          ccif.ramaddr               = ccif.daddr[cache_request];
          ccif.ramWEN                = ccif.dWEN[cache_request];
          ccif.ramstore              = ccif.dstore[cache_request];
          ccif.dwait[cache_request]  = (ccif.ramstate != ACCESS);
          ccif.dwait[~cache_request] = 1'b1;
        end
      end

      default: begin end
    endcase
  end

endmodule