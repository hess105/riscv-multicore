/*
  Eric Villasenor
  evillase@gmail.com

  register file test bench
*/

// mapped needs this
`include "register_file_if.vh"

// mapped timing needs this. 1ns is too fast
`timescale 1 ns / 1 ns

module register_file_tb;

  parameter PERIOD = 10;

  logic CLK = 0, nRST;

  // test vars
  int v1 = 1;
  int v2 = 4721;
  int v3 = 25119;

  // clock
  always #(PERIOD/2) CLK++;

  // interface
  register_file_if rfif ();
  // test program
  test PROG (CLK, nRST, rfif);
  //test PROG ();
  // DUT
`ifndef MAPPED
  register_file DUT(CLK, nRST, rfif);
`else
  register_file DUT(
    .\rfif.rdat2 (rfif.rdat2),
    .\rfif.rdat1 (rfif.rdat1),
    .\rfif.wdat (rfif.wdat),
    .\rfif.rsel2 (rfif.rsel2),
    .\rfif.rsel1 (rfif.rsel1),
    .\rfif.wsel (rfif.wsel),
    .\rfif.WEN (rfif.WEN),
    .\nRST (nRST),
    .\CLK (CLK)
  );
`endif






endmodule

program test(
  input CLK,
  output nRST,
  register_file_if.tb rfif
);

task write_to_reg(
  input logic [4:0] write_sel,
  input logic [31:0] write_data,
  input logic write_en
);
begin

  @(negedge CLK);

  rfif.wsel = write_sel;
  rfif.WEN = write_en;

  @(negedge CLK);

end
endtask

task read_reg(
  input logic which_read,
  input logic [4:0] read_sel
);
begin

  @(negedge CLK);

  if (which_read == 1'b0) begin
    rfif.rsel1 = read_sel;
  end else begin
    rfif.rsel2 = read_sel;
  end

  @(negedge CLK);

end
endtask

initial begin
  write_to_reg(5'b11111, 32'hA, 1'b1);

  read_reg(1'b0, 5'b11111);
end

endprogram
