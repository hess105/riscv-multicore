`include "request_unit_if.vh"

module request_unit(
    input logic CLK,
    input logic nRST,
    request_unit_if.ru ruif
);

logic next_dmemREN, next_dmemWEN;

always_comb begin

    if (ruif.dhit == 1'b1) begin

        // If D-Request complete, we are done instructing
        next_dmemREN = 1'b0;
        next_dmemWEN = 1'b0;

    end else if (ruif.ihit == 1'b1) begin

        // If I-Request complete, prep for next item
        next_dmemREN = ruif.dREN;
        next_dmemWEN = ruif.dWEN;

    end else begin

        // If no flags hit, keep values the same
        next_dmemREN = ruif.dmemREN;
        next_dmemWEN = ruif.dmemWEN;

    end

end

// NO COMBINATIONAL LOGIC IN FLIP FLOP (Thanks 337)
always_ff @ (posedge CLK, negedge nRST) begin

    // Handle nRST First
    if (nRST == 1'b0) begin
        ruif.dmemREN <= 1'b0;
        ruif.dmemWEN <= 1'b0;
    end else begin
        ruif.dmemREN <= next_dmemREN;
        ruif.dmemWEN <= next_dmemWEN;
    end
end

endmodule