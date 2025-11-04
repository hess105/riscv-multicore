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
  input CLK, nRST,
  cache_control_if.cc ccif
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
  // iREN [1:0]
  // iaddr [1:0] [31:0]
  // ccwrite [1:0]
  // cctrans [1:0]
  // dREN [1:0]
  // dWEN [1:0]
  // daddr [1:0] [31:0]
  // dstore [1:0] [31:0]
  // dload [1:0]
  // datmoic [1:0]

  // RAM
  // ramstate [31:0]
  // ramload [31:0]


  // Outputs
  // --------
  // CACHE 0/1
  // --------
  // iload [1:0] [31:0]
  // iwait [1:0]
  // dload [1:0] [31:0]
  // dwait [1:0]

  // RAM
  // ramstore [31:0]
  // ramaddr [31:0]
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
  logic snoop_target, next_snoop_target;
  logic cache_request;
  logic [1:0] dhit;

  always_comb begin
    dhit = '0;

    if (ccif.dWEN[0] || ccif.dREN[0]) begin
      dhit[0] = ~ccif.dwait;
    end else if (ccif.dWEN[1] || ccif.dREN[1])begin
      dhit[1] = ~ccif.dwait;
    end
  end

  // Primary Register
  always_ff @(posedge CLK, negedge nRST) begin
    if (~nRST) begin
      state <= IDLE;
      snoop_target <= '0;
    end else begin
      state <= next_state;
      snoop_target <= next_snoop_target;
    end
  end

  // #################
  // Next State Logic
  // #################
  always_comb begin

    // Defaults
    next_state = state;
    next_snoop_target = snoop_target;

    // Case Statement
    casez (state)
      IDLE: begin
        // If Cache0 or Cache1 want to write, go into writeback
        // else if Cache0 or Cache1 do a cctrans go into arbitration
        // else if Cache0 or Cache1 request instructions go into instruction
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          next_state = WB0;
        end else if ((ccif.dREN[0] && ~dhit[0]) || (ccif.dREN[1] && ~dhit[1])) begin // removed ccif.cctrans[0] || ccif.cctrans[1]
          next_state = ARBITRATE;
        end else if (ccif.iREN[0] || ccif.iREN[1]) begin
          next_state = INSTRUCTION;
        end
      end

      INSTRUCTION: begin
        // Stay in INSTRUCTION until ramstate returns to ACCESS
        if (ccif.ramstate == ACCESS) begin
          next_state = IDLE;
        end
      end
      
      ARBITRATE: begin
        // If Cache0 is requesting a read, snoop into cache1
        // If Cache1 is requesting a read, snoop into cache0
        if (ccif.dREN[0] || ccif.dREN[1]) begin
          next_state = SNOOP;
          next_snoop_target = (ccif.dREN[0]) ? 1'b1 : 1'b0; // variable = (condition) ? true : false;
        end
      end
      
      SNOOP: begin
        // Check if transaction is occuring currently on snoop_target
        // if so, remain in snoop until it completes
        // Else, check if ccwrite for the snoop_target is 1
        // if so, write the data back to ram
        // Else, simply pull the data from the ram
        if (ccif.cctrans[snoop_target]) begin
          next_state = SNOOP;
        end else if (ccif.ccwrite[snoop_target]) begin
          next_state = CACHE_LW0;
        end else begin
          next_state = RAM_LW0;
        end
      end
      
      CACHE_LW0: begin
        // Stay in WB1 until ramstate returns to ACCESS
        if (ccif.ramstate == ACCESS) begin
          next_state = CACHE_LW1;
        end     
      end
      
      CACHE_LW1: begin
        // Stay in WB1 until ramstate returns to ACCESS
        if (ccif.ramstate == ACCESS) begin
          next_state = IDLE;
        end
      end
    
      RAM_LW0: begin
        // Stay in WB1 until ramstate returns to ACCESS
        if (ccif.ramstate == ACCESS) begin
          next_state = RAM_LW1;
        end
      end
      
      RAM_LW1: begin
        // Stay in WB1 until ramstate returns to ACCESS
        if (ccif.ramstate == ACCESS) begin
          next_state = IDLE;
        end
      end

      WB0: begin
        // Stay in WB1 until ramstate returns to ACCESS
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
    ccif.iwait = '0;
    ccif.iload = '0;

    ccif.dwait = '0;
    ccif.dload = '0;

    ccif.ramaddr = '0;
    ccif.ramstore = '0;
    ccif.ramWEN = '0;
    ccif.ramREN = '0;

    ccif.ccsnoopaddr = '0;
    ccif.ccwait = '0;
    ccif.ccinv = '0;

    cache_request = 1'b0;

    // Case Statement
    casez (state)
      IDLE: ;// Nothing... keep defaults

      INSTRUCTION: begin

        // if instruction request, return proper stuff
        if (ccif.iREN[0] || ccif.iREN[1]) begin
          // use cache request to determine what cache to pass back too
          cache_request = (ccif.iREN[0]) ? 1'b0 : 1'b1;
          ccif.iload[cache_request] = ccif.ramload;
          ccif.iwait[cache_request] = ccif.ramstate != ACCESS;
          ccif.ramaddr = ccif.iaddr[cache_request];
          ccif.ramREN = ccif.iREN[cache_request];
        end

      end
      
      ARBITRATE: begin

        ccif.ccsnoopaddr[next_snoop_target] = ccif.daddr[~snoop_target];
        ccif.ccwait[next_snoop_target] = 1'b1;

      end
      
      SNOOP: begin

        // Configure coherence signals
        ccif.ccsnoopaddr[snoop_target] = ccif.daddr[~snoop_target];
        ccif.ccwait[snoop_target] = 1'b1;

      end
      
      CACHE_LW0: begin

        // Hold both caches
        ccif.dwait[0] = ccif.ramstate != ACCESS;
        ccif.dwait[1] = ccif.ramstate != ACCESS;

        // Load snoop target from the other cache
        ccif.dload[~snoop_target] = ccif.dstore[snoop_target];

        // Configure RAM to store the other caches data
        ccif.ramaddr = ccif.daddr[snoop_target];
        ccif.ramstore = ccif.dstore[snoop_target];
        ccif.ramWEN = 1'b1;

        // Configure coherence signals
        ccif.ccsnoopaddr[snoop_target] = ccif.daddr[~snoop_target];
        ccif.ccwait[snoop_target] = 1'b1;

      end
      
      CACHE_LW1: begin

        // Hold both caches
        ccif.dwait[0] = ccif.ramstate != ACCESS;
        ccif.dwait[1] = ccif.ramstate != ACCESS;

        // Load snoop target from the other cache
        ccif.dload[~snoop_target] = ccif.dstore[snoop_target];

        // Configure RAM to store the other caches data
        ccif.ramaddr = ccif.daddr[snoop_target];
        ccif.ramstore = ccif.dstore[snoop_target];
        ccif.ramWEN = 1'b1;

        // Configure coherence signals
        ccif.ccsnoopaddr[snoop_target] = ccif.daddr[~snoop_target];
        ccif.ccwait[snoop_target] = 1'b1;

      end
      
      RAM_LW0: begin

        // Propely assign data to be pulled from the ram
        ccif.dwait[~snoop_target] = ccif.ramstate != ACCESS;
        ccif.dload[~snoop_target] = ccif.ramload;
        ccif.ramaddr = ccif.daddr[~snoop_target];
        ccif.ramREN = ccif.dREN[~snoop_target];

        // tell ccwait we are busy?
        ccif.ccwait[snoop_target] = 1'b1;

      end
      
      RAM_LW1: begin

        // Propely assign data to be pulled from the ram
        ccif.dwait[~snoop_target] = ccif.ramstate != ACCESS;
        ccif.dload[~snoop_target] = ccif.ramload;
        ccif.ramaddr = ccif.daddr[~snoop_target];
        ccif.ramREN = ccif.dREN[~snoop_target];

        ccif.ccwait[snoop_target] = 1'b1;

      end

      WB0: begin
        // if purely a writeback request we do this shiii
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          // use cache request to determine what cache to pass back too
          cache_request = (ccif.dWEN[0]) ? 1'b0 : 1'b1;

          ccif.ramaddr = ccif.daddr[cache_request];
          ccif.ramWEN = ccif.dWEN[cache_request];
          ccif.ramstore = ccif.dstore[cache_request];
          ccif.ccwait[cache_request] = 1'b1;
        end

      end

      WB1: begin
        // if purely a writeback request we do this shiii
        if (ccif.dWEN[0] || ccif.dWEN[1]) begin
          // use cache request to determine what cache to pass back too
          cache_request = (ccif.dWEN[0]) ? 1'b0 : 1'b1;

          ccif.ramaddr = ccif.daddr[cache_request];
          ccif.ramWEN = ccif.dWEN[cache_request];
          ccif.ramstore = ccif.dstore[cache_request];
          ccif.ccwait[cache_request] = 1'b1;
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
