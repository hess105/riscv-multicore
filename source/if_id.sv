`include "if_id_if.vh"
`include "cpu_types_pkg.vh"

module if_id (
    input logic CLK,
    input logic nRST,
    if_id_if.ifid ifid
);

    import cpu_types_pkg::*;

    always_ff @(posedge CLK, negedge nRST) begin

        if (nRST == 1'b0) begin

            ifid.halt_out <= '0;
            ifid.instr_out <= '0;
            ifid.pc_out <= '0;
            ifid.halt_out <= '0;

        end else begin 

            if (ifid.flush == 1'b1) begin

                ifid.halt_out <= '0;
                ifid.instr_out <= '0;
                ifid.pc_out <= '0;
                ifid.halt_out <= '0;

        end else if (ifid.enable == 1'b1) begin

                ifid.halt_out <= ifid.halt_out;
                ifid.instr_out <= ifid.instr_in;
                ifid.pc_out <= ifid.pc_in;
                ifid.halt_out <= ifid.halt_in;
            
            end
        end 
    end

endmodule