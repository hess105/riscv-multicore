`include "ex_mem_if.vh"
`include "cpu_types_pkg.vh"

module ex_mem (
    input logic CLK,
    input logic nRST,
    ex_mem_if.exme exme
);

    import cpu_types_pkg::*;

    always_ff @(posedge CLK, negedge nRST) begin

        if (nRST == 1'b0 || exme.flush == 1'b1) begin

            
            exme.pc_out <= '0;
            exme.ALUOut_out <= '0;

            exme.rdat2_out <= '0;

            exme.rd_out <= '0;

            exme.RegWrite_out <= 1'b0;
            exme.MemToReg_out <= 1'b0;
            exme.MemRead_out <= 1'b0;
            exme.MemWrite_out <= 1'b0;
            exme.PcToReg_out <= 1'b0;

            // DEBUG
            exme.instr_out <= '0;

        end else if (exme.enable == 1'b1) begin

            
            exme.pc_out <= exme.pc_in;
            exme.ALUOut_out <= exme.ALUOut_in;

            exme.rdat2_out <= exme.rdat2_in;

            exme.rd_out <= exme.rd_in;

            exme.RegWrite_out <= exme.RegWrite_in;
            exme.MemToReg_out <= exme.MemToReg_in;
            exme.MemRead_out <= exme.MemRead_in;
            exme.MemWrite_out <= exme.MemWrite_in;
            exme.PcToReg_out <= exme.PcToReg_in;

            // DEBUG
            exme.instr_out <= exme.instr_in;
            
        end

    end

endmodule