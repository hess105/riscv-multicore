`include "forward_unit_if.vh"
`include "cpu_types_pkg.vh"

module forward_unit (
    forward_unit_if.fu fuif
);

    // import cpu_types_pkg::*;

    always_comb begin
        
        // ForwardA Logic

        // Default: No Forwarding
        fuif.ForwardA = 2'b00;

        // EX MEM Hazard
        // Ex needs value from Mem stage
        if (fuif.RegWrite_Mem && (fuif.rd_mem != 5'b00000) && (fuif.rd_mem == fuif.rs1_ex)) begin
            fuif.ForwardA = 2'b01; // Forward Port A to be ALU result from MEM stage
        end 

        // EX WB Hazard
        // Ex needs value from WB stage
        else if (fuif.RegWrite_wb && (fuif.rd_wb != 5'b00000) && (fuif.rd_wb == fuif.rs1_ex)) begin
            fuif.ForwardA = 2'b10; // Forward Port A to be result from WB stage
        end


        // ForwardB Logic

        // Default: No Forwarding
        fuif.ForwardB = 2'b00;

        // EX MEM Hazard
        // Ex needs value from Mem stage
        if (fuif.RegWrite_Mem && (fuif.rd_mem != 5'b00000) && (fuif.rd_mem == fuif.rs2_ex)) begin
            fuif.ForwardB = 2'b01; // Forward Port B to be ALU result from MEM stage
        end 

        // EX WB Hazard
        // Ex needs value from WB stage
        else if (fuif.RegWrite_wb && (fuif.rd_wb != 5'b00000) && (fuif.rd_wb == fuif.rs2_ex)) begin
            fuif.ForwardB = 2'b10; // Forward Port B to be result from WB stage
        end

    end

endmodule