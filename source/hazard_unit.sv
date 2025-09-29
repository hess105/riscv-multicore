`include "forward_unit_if.vh"
`include "cpu_types_pkg.vh"

module hazard_unit (
    hazard_unit_if.huif huif
);

    import cpu_types_pkg::*;

    always_comb begin

        huif.NOP = 1'b0;
        huif.PCWrite = 1'b1;
        huif.ifidWEN = 1'b1;

        if (huif.MemRead == 1'b1) begin
            if ((huif.rd == huif.instr[19:15]) || (huif.rd == huif.instr[24:20])) begin // RD == RS1 OR RD == RS2
                huif.NOP = 1'b1;
                huif.PCWrite = 1'b0;
                huif.ifidWEN = 1'b0;
            end
        end
    end

endmodule