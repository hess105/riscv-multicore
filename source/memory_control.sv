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
  parameter CPUS = 1;
  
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

  // Primary Register
  always_ff @(posedge CLK, negedge nRST) begin
    if (~nRST) begin
      state <= IDLE;
    end else begin
      state <= next_state;
    end
  end

  // #################
  // Next State Logic
  // #################
  always_comb begin

    // Defaults
    next_state = state

    // Case Statement
    casez (state)
      IDLE: begin

      end

      INSTRUCTION: begin

      end
      
      WB0: begin

      end
      
      WB1: begin

      end
      
      ARBITRATE: begin

      end
      
      SNOOP: begin

      end
      
      CACHE_LW0: begin

      end
      
      CACHE_LW1: begin

      end
      
      RAM_LW0: begin

      end
      
      RAM_LW1: begin

      end
      
      default: 
    endcase
  end

  // ###################
  // State Output Logic
  // ###################
  
  always_comb begin
    // Defaults

    // Case Statement
    casez (state)
      IDLE: begin

      end

      INSTRUCTION: begin

      end
      
      WB0: begin

      end
      
      WB1: begin

      end
      
      ARBITRATE: begin

      end
      
      SNOOP: begin

      end
      
      CACHE_LW0: begin

      end
      
      CACHE_LW1: begin

      end
      
      RAM_LW0: begin

      end
      
      RAM_LW1: begin

      end
      
      default: 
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
