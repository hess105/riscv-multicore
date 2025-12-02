`include "ex_mem_if.vh"
`include "cpu_types_pkg.vh"

module ex_mem (
    input logic CLK,
    input logic nRST,
    ex_mem_if.exme exme
);

    import cpu_types_pkg::*;

    always_ff @(posedge CLK, negedge nRST) begin

        if (nRST == 1'b0) begin

            exme.halt_out <= '0;

            exme.pc_out <= '0;
            exme.ALUOut_out <= '0;
            exme.rdat2_out <= '0;
            exme.rd_out <= '0;
            exme.RegWrite_out <= 1'b0;
            exme.MemToReg_out <= 1'b0;
            exme.MemRead_out <= 1'b0;
            exme.MemWrite_out <= 1'b0;
            exme.PcToReg_out <= 1'b0;
            exme.instr_out <= '0;
            exme.Datomic_out <= 1'b0;

            exme.Jump_out <= '0;
            exme.Jalr_out <= '0;
            exme.Branch_out <= '0;
            exme.Branch_Taken_out <= '0;

            exme.br_target_out <= '0;
            exme.jal_target_out <= '0;
            exme.jalr_target_out <= '0;

        end else begin 
            if (exme.flush == 1'b1) begin

            exme.halt_out <= '0;

            exme.pc_out <= '0;
            exme.ALUOut_out <= '0;
            exme.rdat2_out <= '0;
            exme.rd_out <= '0;
            exme.RegWrite_out <= 1'b0;
            exme.MemToReg_out <= 1'b0;
            exme.MemRead_out <= 1'b0;
            exme.MemWrite_out <= 1'b0;
            exme.PcToReg_out <= 1'b0;
            exme.instr_out <= '0;
            exme.Datomic_out <= 1'b0;

            exme.Jump_out <= '0;
            exme.Jalr_out <= '0;
            exme.Branch_out <= '0;
            exme.Branch_Taken_out <= '0;

            exme.br_target_out <= '0;
            exme.jal_target_out <= '0;
            exme.jalr_target_out <= '0;

        end
            else if (exme.enable == 1'b1) begin

                exme.halt_out <= exme.halt_in;

                exme.pc_out <= exme.pc_in;
                exme.ALUOut_out <= exme.ALUOut_in;
                exme.rdat2_out <= exme.rdat2_in;
                exme.rd_out <= exme.rd_in;
                exme.RegWrite_out <= exme.RegWrite_in;
                exme.MemToReg_out <= exme.MemToReg_in;
                exme.MemRead_out <= exme.MemRead_in;
                exme.MemWrite_out <= exme.MemWrite_in;
                exme.PcToReg_out <= exme.PcToReg_in;
                exme.instr_out <= exme.instr_in;
                exme.Datomic_out <= exme.Datomic_in;

                exme.Jump_out <= exme.Jump_in;
                exme.Jalr_out <= exme.Jalr_in;
                exme.Branch_out <= exme.Branch_in;
                exme.Branch_Taken_out <= exme.Branch_Taken_in;

                exme.br_target_out <= exme.br_target_in;
                exme.jal_target_out <= exme.jal_target_in;
                exme.jalr_target_out <= exme.jalr_target_in;
                
            end
        end

    end

endmodule