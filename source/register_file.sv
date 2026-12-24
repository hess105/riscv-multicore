`timescale 1ns / 10ps
`include "register_file_if.vh"

// 32 x 32 registers, x0 reads as zero.
// Written on the falling edge so ID can read a value in the same cycle WB writes it.
module register_file (
  input logic clk,
  input logic nrst,
  register_file_if.rf rfif
);
  logic [31:0][31:0] register;

  assign rfif.rdat1 = register[rfif.rsel1];
  assign rfif.rdat2 = register[rfif.rsel2];

  always_ff @(negedge clk, negedge nrst) begin
    if (!nrst)                           register <= '0;
    else if (rfif.WEN && rfif.wsel != 0) register[rfif.wsel] <= rfif.wdat;
  end

endmodule
