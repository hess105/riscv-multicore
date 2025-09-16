`include "request_unit_if.vh"

module request_unit(
    input logic CLK,
    input logic nRST,
    request_unit_if.ru ruif
);

logic next_dREN, next_dWEN;

always_comb begin

    if (ruif.dhit == 1'b1) begin

        // If D-Request complete, we are done instructing
        next_dREN = 1'b0;
        next_dWEN = 1'b0;

    end else if (ruif.ihit == 1'b1) begin

        // If I-Request complete, prep for next item
        next_dREN = ruif.MemRead;
        next_dWEN = ruif.MemWrite;

    end else begin

        // If no flags hit, keep values the same
        next_dREN = ruif.dREN;
        next_dWEN = ruif.dWEN;

    end

end

// NO COMBINATIONAL LOGIC IN FLIP FLOP (Thanks 337)
always_ff @ (posedge CLK, negedge nRST) begin

    // Handle nRST First
    if (nRST == 1'b0) begin
        ruif.dREN <= 1'b0;
        ruif.dWEN <= 1'b0;
    end else begin
        ruif.dREN <= next_dREN;
        ruif.dWEN <= next_dWEN;
    end
end

endmodule