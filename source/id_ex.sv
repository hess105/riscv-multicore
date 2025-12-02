`include "id_ex_if.vh"
`include "cpu_types_pkg.vh"

module id_ex (
    input logic CLK,
    input logic nRST,
    id_ex_if.idex idex
);

    import cpu_types_pkg::*;

    always_ff @(posedge CLK, negedge nRST) begin

        if (nRST == 1'b0) begin

            idex.halt_out <= '0;

            idex.pc_out <= '0;
            idex.instr_out <= '0;
            idex.imm_out <= '0;

            idex.rd_out <= '0;
            idex.rs1_out <= '0;
            idex.rs2_out <= '0;
            idex.rdat1_out <= '0;
            idex.rdat2_out <= '0;

            idex.RegWrite_out <= 1'b0;
            idex.MemToReg_out <= 1'b0;
            idex.MemRead_out <= 1'b0;
            idex.MemWrite_out <= 1'b0;
            idex.PcToReg_out <= 1'b0;
            idex.Jump_out <= 1'b0;
            idex.Jalr_out <= 1'b0;
            idex.Branch_out <= 1'b0;
            idex.Datomic_out <= 1'b0;

            idex.ALUOp_out <= ALU_ADD;
            idex.FlagSel_out <= 4'b0000;

            idex.ALUSrcA_out <= 2'b00;
            idex.ALUSrcB_out <= 1'b0;

            idex.br_target_out <= '0;
            idex.jal_target_out <= '0;
            idex.jalr_target_out <= '0;

        end else begin
            if (idex.flush == 1'b1) begin

                idex.halt_out <= '0;

                idex.pc_out <= '0;
                idex.instr_out <= '0;
                idex.imm_out <= '0;

                idex.rd_out <= '0;
                idex.rs1_out <= '0;
                idex.rs2_out <= '0;
                idex.rdat1_out <= '0;
                idex.rdat2_out <= '0;

                idex.RegWrite_out <= 1'b0;
                idex.MemToReg_out <= 1'b0;
                idex.MemRead_out <= 1'b0;
                idex.MemWrite_out <= 1'b0;
                idex.PcToReg_out <= 1'b0;
                idex.Jump_out <= 1'b0;
                idex.Jalr_out <= 1'b0;
                idex.Branch_out <= 1'b0;
                idex.Datomic_out <= 1'b0;

                idex.ALUOp_out <= ALU_ADD;
                idex.FlagSel_out <= 4'b0000;

                idex.ALUSrcA_out <= 2'b00;
                idex.ALUSrcB_out <= 1'b0;

                idex.br_target_out <= '0;
                idex.jal_target_out <= '0;
                idex.jalr_target_out <= '0;

            end
                else if (idex.enable == 1'b1) begin

                idex.halt_out <= idex.halt_in;

                idex.pc_out <= idex.pc_in;
                idex.instr_out <= idex.instr_in;
                idex.imm_out <= idex.imm_in;

                idex.rd_out <= idex.rd_in;
                idex.rs1_out <= idex.rs1_in;
                idex.rs2_out <= idex.rs2_in;
                idex.rdat1_out <= idex.rdat1_in;
                idex.rdat2_out <= idex.rdat2_in;

                idex.RegWrite_out <= idex.RegWrite_in;
                idex.MemToReg_out <= idex.MemToReg_in;
                idex.MemRead_out <= idex.MemRead_in;
                idex.MemWrite_out <= idex.MemWrite_in;
                idex.PcToReg_out <= idex.PcToReg_in;
                idex.Jump_out <= idex.Jump_in;
                idex.Jalr_out <= idex.Jalr_in;
                idex.Branch_out <= idex.Branch_in;
                idex.Datomic_out <= idex.Datomic_in;

                idex.ALUOp_out <= idex.ALUOp_in;
                idex.FlagSel_out <= idex.FlagSel_in;

                idex.ALUSrcA_out <= idex.ALUSrcA_in;
                idex.ALUSrcB_out <= idex.ALUSrcB_in;

                idex.br_target_out <= idex.br_target_in;
                idex.jal_target_out <= idex.jal_target_in;
                idex.jalr_target_out <= idex.jalr_target_in;
                
            end
        end

    end

endmodule