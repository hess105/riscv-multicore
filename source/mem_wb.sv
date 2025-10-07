`include "mem_wb_if.vh"
`include "cpu_types_pkg.vh"

module mem_wb (
    input logic CLK,
    input logic nRST,
    mem_wb_if.mewb mewb
);

    import cpu_types_pkg::*;

    always_ff @(posedge CLK, negedge nRST) begin

        if (nRST == 1'b0) begin

            mewb.halt_out <= '0;

            mewb.pc_out <= '0;
            mewb.instr_out <= '0;
            mewb.ALUOut_out <= '0;
            mewb.dmem_out <= '0;

            mewb.rd_out <= '0;

            mewb.RegWrite_out <= 1'b0;
            mewb.MemToReg_out <= 1'b0;
            mewb.PcToReg_out <= 1'b0;

        end else begin 
                if (mewb.flush == 1'b1) begin

                mewb.halt_out <= '0;

                mewb.pc_out <= '0;
                mewb.instr_out <= '0;
                mewb.ALUOut_out <= '0;
                mewb.dmem_out <= '0;

                mewb.rd_out <= '0;

                mewb.RegWrite_out <= 1'b0;
                mewb.MemToReg_out <= 1'b0;
                mewb.PcToReg_out <= 1'b0;

            end
                else if (mewb.enable == 1'b1) begin

                mewb.halt_out <= mewb.halt_in;

                mewb.pc_out <= mewb.pc_in;
                mewb.instr_out <= mewb.instr_in;
                mewb.ALUOut_out <= mewb.ALUOut_in;
                mewb.dmem_out <= mewb.dmem_in;
                
                mewb.rd_out <= mewb.rd_in;

                mewb.RegWrite_out <= mewb.RegWrite_in;
                mewb.MemToReg_out <= mewb.MemToReg_in;
                mewb.PcToReg_out <= mewb.PcToReg_in;
                
            end
        end

    end

endmodule