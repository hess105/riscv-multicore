`include "program_counter_if.vh"
`include "cpu_types_pkg.vh"

module program_counter (
    input logic CLK,
    input logic nRST,
    program_counter_if.pcif pcif
);
    import cpu_types_pkg::*;

    always_ff @(posedge CLK, negedge nRST) begin
        if (nRST == 1'b0) begin
            pcif.pc <= pcif.PC_INIT;
        end else if (pcif.pcEN == 1'b1) begin
            pcif.pc <= pcif.next_pc;
        end
    end

endmodule