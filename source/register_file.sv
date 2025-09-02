`timescale 1ns / 10ps
`include "register_file_if.vh"

module register_file(
    input logic clk,
    input logic nrst,
    register_file_if.rf rfif
);

// create 32 x 32 register
logic [31:0] [31:0] register;

always_comb begin
    rfif.rdat1 = register[rfif.rsel1];
    rfif.rdat2 = register[rfif.rsel2];
end

always_ff @(posedge clk, negedge nrst) begin

    if (~nrst) begin
        register[31:0] <= '0;
    end else begin
        if (rfif.WEN == 1'b1) begin
            if (rfif.wsel != 5'b00000) begin
                register[rfif.wsel] <= rfif.wdat;
            end
        end
        register[0] = 32'b0; //redundant?
    end
    
end



endmodule
