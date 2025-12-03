/*
  Eric Villasenor
  evillase@gmail.com

  this block is the coherence protocol
  and artibtration for ram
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

  // number of cpus for cc
  // parameter CPUS = 1;

  // ##############
  // Author's Note
  // ##############

  // Inputs
  // --------

  // CACHE 0/1
  // --------
  // iREN      [1:0]
  // iaddr     [1:0] [31:0]
  // ccwrite   [1:0]
  // cctrans   [1:0]
  // dREN      [1:0]
  // dWEN      [1:0]
  // daddr     [1:0] [31:0]
  // dstore    [1:0] [31:0]
  // dload     [1:0]
  // datmoic   [1:0]

  // RAM
  // ramstate [31:0]
  // ramload  [31:0]


  // Outputs
  // --------
  // CACHE 0/1
  // --------
  // iload    [1:0] [31:0]
  // iwait    [1:0]
  // dload    [1:0] [31:0]
  // dwait    [1:0]

  // RAM
  // ramstore [31:0]
  // ramaddr  [31:0]
  // ramWEN
  // ramREN

  // WHAT DOES SNOOP_TARGET IMPLY

  // using ~snoop_target refers to the original cache making the request
  // using snoop_target refers to the other cache...


  // ################
  // MULTICORE BEGIN
  // ################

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

  // Primary Register
  always_ff @(posedge CLK, negedge nRST) begin
    if (~nRST) begin
      state        <= IDLE;
      snoop_target <= '0;
    end else begin
      state        <= next_state;
      snoop_target <= next_snoop_target;
    end
  end

  // #################
  // Next State Logic
  // #################
  always_comb begin

    // Defaults
    next_state        = state;
    next_snoop_target = snoop_target;

    // Case Statement
    casez (state)
      IDLE: begin
        // Writeback has highest priority globally
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          next_state = WB0;

        // Only true read misses go to ARBITRATE (no longer triggered by cctrans)
        end else if ((ccif.dREN[0] && ~dhit[0]) ||
                     (ccif.dREN[1] && ~dhit[1])) begin
          next_state = ARBITRATE;

        // Instruction fetches
        end else if (ccif.iREN[0] || ccif.iREN[1]) begin
          next_state = INSTRUCTION;
        end
      end

      INSTRUCTION: begin
        // Writeback has highest priority even during instruction fetch
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          next_state = WB0;
        end else begin
          // Stay in INSTRUCTION until ramstate returns to ACCESS
          if (ccif.ramstate == ACCESS) begin
            next_state = IDLE;
          end
        end
      end
      
      ARBITRATE: begin
        // Writeback has highest priority, even while arbitrating a read miss
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          next_state = WB0;
        end else begin
          // If Cache0 is requesting a read, snoop into cache1
          // If Cache1 is requesting a read, snoop into cache0
          if (ccif.dREN[0] || ccif.dREN[1]) begin
            next_state        = SNOOP;
            next_snoop_target = (ccif.dREN[0]) ? 1'b1 : 1'b0; // snoop the other cache
          end else begin
            // if no active read request, just return to IDLE
            next_state = IDLE;
          end
        end
      end
      
      SNOOP: begin
        // Writeback has highest priority, even while snooping
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          next_state = WB0;
        end else begin
          // If the snooped cache will write back (dirty), go through CACHE_LW.
          // Otherwise, just pull from RAM.
          if (ccif.ccwrite[snoop_target]) begin
            next_state = CACHE_LW0;
          end else begin
            next_state = RAM_LW0;
          end
        end
      end
      
      CACHE_LW0: begin
        // Stay in CACHE_LW0 until ramstate returns to ACCESS
        if (ccif.ramstate == ACCESS) begin
          next_state = CACHE_LW1;
        end     
      end
      
      CACHE_LW1: begin
        // After the second beat of the snoop writeback, we return to IDLE;
        // the requester will re-arbitrate and get RAM_LW on the next miss.
        if (ccif.ramstate == ACCESS) begin
          next_state = IDLE;
        end
      end
    
      RAM_LW0: begin
        // Writeback has highest priority, even while doing ram load
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          next_state = WB0;
        end else begin
          // Stay in RAM_LW0 until ramstate returns to ACCESS
          if (ccif.ramstate == ACCESS) begin
            next_state = RAM_LW1;
          end
        end
      end
      
      RAM_LW1: begin
        // Writeback has highest priority
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          next_state = WB0;
        end else begin
          // Stay in RAM_LW1 until ramstate returns to ACCESS
          if (ccif.ramstate == ACCESS) begin
            next_state = IDLE;
          end
        end
      end

      WB0: begin
        // Stay in WB0 until ramstate returns to ACCESS
        if (ccif.ramstate == ACCESS) begin
          next_state = WB1;
        end
      end

      WB1: begin
        // Stay in WB1 until ramstate returns to ACCESS
        if (ccif.ramstate == ACCESS) begin
          next_state = IDLE;
        end
      end
      
      default: begin
        ; // nothin
      end 
    endcase
  end

  // ###################
  // State Output Logic
  // ###################

  always_comb begin
    // Defaults
    // Stall everyone by default; only the active owner sees wait=0
    ccif.iwait = 2'b11;
    ccif.iload = '0;

    ccif.dwait = 2'b11;
    ccif.dload = '0;

    ccif.ramaddr  = '0;
    ccif.ramstore = '0;
    ccif.ramWEN   = '0;
    ccif.ramREN   = '0;

    ccif.ccsnoopaddr = '0;
    ccif.ccwait      = '0;

    // MSI invalidate: each cache's ccwrite invalidates the *other* cache
    // ccif.ccinv[0] = ccif.ccwrite[1];
    // ccif.ccinv[1] = ccif.ccwrite[0];
    ccif.ccinv[0] = 0;
    ccif.ccinv[1] = 0;
    
    if(ccif.ccwrite[0]) begin
      ccif.ccinv[1] = 1'b1;
      ccif.ccsnoopaddr = ccif.daddr[0];
    end
    else if(ccif.ccwrite[1]) begin
      ccif.ccinv[0] = 1'b1;
      ccif.ccsnoopaddr = ccif.daddr[1];
    end

    cache_request = 1'b0;

    // Case Statement
    casez (state)
      IDLE: begin
        // Handle pure writebacks first
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          cache_request = (ccif.dWEN[0]) ? 1'b0 : 1'b1;
          ccif.dwait[cache_request]  = 1'b1;
          ccif.dwait[~cache_request] = 1'b1;

        // Handle read misses (dhit == 0) that will go to ARBITRATE
        end else if ((ccif.dREN[0] && ~dhit[0]) ||
                     (ccif.dREN[1] && ~dhit[1])) begin
          cache_request = (ccif.dREN[0] && ~dhit[0]) ? 1'b0 : 1'b1;
          ccif.dwait[cache_request]  = 1'b1;
          ccif.dwait[~cache_request] = 1'b1;
          ccif.ccwait[(cache_request == 1'b0) ? 1'b1 : 1'b0] = 1'b1;

        // Handle instruction fetch requests
        end else if (ccif.iREN[0] || ccif.iREN[1]) begin
          cache_request = (ccif.iREN[0]) ? 1'b0 : 1'b1;
          ccif.iwait[cache_request]  = 1'b1;
          ccif.iwait[~cache_request] = 1'b1;
        end
      end

      INSTRUCTION: begin
        if (ccif.iREN[0] || ccif.iREN[1]) begin
          cache_request = (ccif.iREN[0]) ? 1'b0 : 1'b1;

          ccif.iload[cache_request] = ccif.ramload;
          ccif.iwait[cache_request]  = (ccif.ramstate != ACCESS);
          ccif.iwait[~cache_request] = 1'b1;

          ccif.ramaddr = ccif.iaddr[cache_request];
          ccif.ramREN  = ccif.iREN[cache_request];
        end
      end
      
      ARBITRATE: begin
        // Determine which cache made the read request (miss)
        if (ccif.dREN[0] || ccif.dREN[1]) begin
          cache_request = (ccif.dREN[0]) ? 1'b0 : 1'b1;

          // Hold requesting cache while we snoop the other
          ccif.dwait[cache_request]  = 1'b1;
          ccif.dwait[~cache_request] = 1'b1;

          // One-cycle snoop "poke" to the *other* cache
          ccif.ccsnoopaddr[(cache_request == 1'b0) ? 1'b1 : 1'b0] = ccif.daddr[cache_request];
          ccif.ccwait[(cache_request == 1'b0) ? 1'b1 : 1'b0]      = 1'b1;
        end
      end
      
      SNOOP: begin
        // Configure coherence snoop address continuously (just in case)
        ccif.ccsnoopaddr[snoop_target] = ccif.daddr[~snoop_target];

        // Hold both caches while snoop/decision is happening
        ccif.dwait[0] = 1'b1;
        ccif.dwait[1] = 1'b1;
      end
      
      CACHE_LW0: begin
        // This state corresponds to the snooped cache doing SNOOPWB0.
        // Give the handshake to snoop_target so its SNOOPWB0 can progress.
        ccif.dwait[snoop_target]   = (ccif.ramstate != ACCESS); // snooped cache
        ccif.dwait[~snoop_target]  = 1'b1;                      // requester stalls

        // Configure RAM to store the other cache's data (word 0)
        ccif.ramaddr  = ccif.daddr[snoop_target];
        ccif.ramstore = ccif.dstore[snoop_target];
        ccif.ramWEN   = 1'b1;
      end
      
      CACHE_LW1: begin
        // This state corresponds to the snooped cache doing SNOOPWB1.
        // Same handshake: snooped cache is the owner.
        ccif.dwait[snoop_target]   = (ccif.ramstate != ACCESS);
        ccif.dwait[~snoop_target]  = 1'b1;

        // Configure RAM to store the other cache's data (word 1)
        ccif.ramaddr  = ccif.daddr[snoop_target];
        ccif.ramstore = ccif.dstore[snoop_target];
        ccif.ramWEN   = 1'b1;
      end
      
      RAM_LW0: begin
        // Original requester is ~snoop_target
        ccif.dwait[~snoop_target] = (ccif.ramstate != ACCESS);
        ccif.dwait[snoop_target]  = 1'b1;

        ccif.dload[~snoop_target] = ccif.ramload;
        ccif.ramaddr              = ccif.daddr[~snoop_target];
        ccif.ramREN               = ccif.dREN[~snoop_target];
      end
      
      RAM_LW1: begin
        ccif.dwait[~snoop_target] = (ccif.ramstate != ACCESS);
        ccif.dwait[snoop_target]  = 1'b1;

        ccif.dload[~snoop_target] = ccif.ramload;
        ccif.ramaddr              = ccif.daddr[~snoop_target];
        ccif.ramREN               = ccif.dREN[~snoop_target];
      end

      WB0: begin
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          cache_request = (ccif.dWEN[0]) ? 1'b0 : 1'b1;

          ccif.ramaddr  = ccif.daddr[cache_request];
          ccif.ramWEN   = ccif.dWEN[cache_request];
          ccif.ramstore = ccif.dstore[cache_request];

          ccif.dwait[cache_request]  = (ccif.ramstate != ACCESS);
          ccif.dwait[~cache_request] = 1'b1;
        end
      end

      WB1: begin
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          cache_request = (ccif.dWEN[0]) ? 1'b0 : 1'b1;

          ccif.ramaddr  = ccif.daddr[cache_request];
          ccif.ramWEN   = ccif.dWEN[cache_request];
          ccif.ramstore = ccif.dstore[cache_request];

          ccif.dwait[cache_request]  = (ccif.ramstate != ACCESS);
          ccif.dwait[~cache_request] = 1'b1;
        end
      end
      
      default: begin
        ; // nothing
      end
    endcase

  end
  

  // ##############
  // MULTICORE END
  // ##############

  /*
  always_comb begin

    ccif.iwait = 1'b1;
    ccif.dwait = 1'b1;
    ccif.iload = '0;
    ccif.dload = '0;

    ccif.ramstore = '0;
    ccif.ramaddr = '0;
    ccif.ramWEN = 1'b0;
    ccif.ramREN = 1'b0;

    ccif.ccwait = '0;
    ccif.ccinv = '0;
    ccif.ccsnoopaddr = '0;

    // STORE
    if (ccif.dWEN == 1'b1) begin

      // Assume this is parsed separately
      ccif.ramaddr = ccif.daddr; // tell what addy
      ccif.ramstore = ccif.dstore; // tell what to store at addy

      ccif.ramWEN = 1'b1;
      ccif.ramREN = 1'b0;

      if (ccif.ramstate == ACCESS) begin
        ccif.dwait = 1'b0;
      end

    // LOAD
    end else if (ccif.dREN == 1'b1) begin

      ccif.ramaddr = ccif.daddr;

      ccif.ramWEN = 1'b0;
      ccif.ramREN = 1'b1;

      if (ccif.ramstate == ACCESS) begin
        ccif.dwait = 1'b0;
        ccif.dload= ccif.ramload;
      end

    // ALU Functions...
    end else if (ccif.iREN == 1'b1) begin
      ccif.ramaddr = ccif.iaddr;
      ccif.ramREN = 1'b1; //def
      ccif.ramWEN = 1'b0; //def

      if (ccif.ramstate == ACCESS) begin
        ccif.iwait = 1'b0;
        ccif.iload = ccif.ramload;
      end
    end

  end
  */
  /*
  assign ccif.iwait = ~(ccif.iREN && ~ccif.dWEN && ~ccif.dREN && ccif.ramstate == ACCESS);
  assign ccif.dwait = ~((ccif.dWEN || ccif.dREN) && ccif.ramstate == ACCESS);
  assign ccif.iload = (ccif.iREN == 1)? ccif.ramload :'0;
  assign ccif.dload = ccif.ramload;

  assign ccif.ramstore = ccif.dstore;
  assign ccif.ramWEN = ccif.dWEN;
  assign ccif.ramaddr = (ccif.dREN == 1 || ccif.dWEN == 1)? ccif.daddr : ccif.iaddr;
  assign ccif.ramREN = (ccif.dREN | ccif.iREN) & ~ccif.dWEN;
  */


endmodule