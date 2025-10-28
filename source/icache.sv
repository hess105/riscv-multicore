/*
  Gray Dufilho

  this block holds the i cache implementation
*/
`include "datapath_cache_if.vh"
`include "caches_if.vh"
`include "cpu_types_pkg.vh"

module icache (
  input logic CLK, nRST,
  datapath_cache_if.cache dcif,
  caches_if cif
);

    import cpu_types_pkg::*;

    // #################
    // Initialize State
    // #################

    // Initialize FSM
    typedef enum logic [1:0]{ 
        IDLE,
        FETCH,
        WAIT,
        UPDATE
    } state_t;

    state_t current_state, next_state;

    // 16 Frames
    icache_frame cache_mem [15:0];

    // Output Frame
    icache_frame cache_output;

    // ###############
    // Decode Address
    // ###############

    icachef_t addr;
    logic [IIDX_W-1:0] index;
    logic [ITAG_W-1:0] tag;
    logic [IBYT_W-1:0] bytoff;
    always_comb begin
         addr = icachef_t'(dcif.imemaddr);
         index = addr.idx;
         tag = addr.tag;
         bytoff = addr.bytoff;
    end

    // ####################
    // Combinational Logic
    // ####################

    // Data Output (Combinationally Set)
    assign cache_output = cache_mem[index];

    // Ihit Logic
    // Ihit combinationally set if there is a read enable, 
    // valid is 1, and tag matches addr tag
    assign dcif.ihit = dcif.imemREN && (cache_output.valid && (cache_output.tag == tag));


    // Imemload logic
    // load data, if no hit then controller will disregard
    assign dcif.imemload = cache_output.data;

    // Controller iaddr
    // iaddr is the same from datapath (current)
    assign cif.iaddr = dcif.imemaddr;

    // ##########
    // FSM Logic
    // ##########

    always_comb begin
        
        //defaults (keep state and no mem req)
        next_state = current_state;
        cif.iREN = '0;

        case (current_state)
            IDLE: begin
                // check if there is read and no hit
                if (dcif.imemREN && (!dcif.ihit)) begin
                    next_state = FETCH;
                end
            end
            FETCH: begin
                // prompt memory controller for read
                cif.iREN = 1'b1;
                next_state = FETCH;
                if (!cif.iwait) begin
                    next_state = IDLE;
                end
            end
            WAIT: begin
                // memory controller has data 
                if (!cif.iwait) begin
                    next_state = UPDATE;
                end 
            end
            UPDATE: begin
                //reset back to IDLE
                next_state = IDLE;
            end
        endcase
    end

    always_ff @(posedge CLK, negedge nRST) begin
        if (!nRST) begin
            current_state <= IDLE;
            
            // if reset then invalidate all frames
            for (int i = 0; i < 16; i++) begin
                cache_mem[i].tag <= '0;
                cache_mem[i].data <= '0;
                cache_mem[i].valid <= 1'b0;
            end
        end else begin
            //advance to next state
            current_state <= next_state;
            
            // write correct data into cache from ram when valid
            if ((current_state == FETCH) && !cif.iwait) begin
                cache_mem[index].valid <= 1'b1;
                cache_mem[index].tag <= tag;
                cache_mem[index].data <= cif.iload;
            end
        end
    end

endmodule
