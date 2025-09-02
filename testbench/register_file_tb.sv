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
    .\nrst (nRST),
    .\clk (CLK)
  );
`endif

endmodule

program test(
  input logic CLK,
  output logic nRST,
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
  rfif.wdat = write_data;
  rfif.WEN = write_en;

  @(posedge CLK);

  rfif.WEN = 1'b0;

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

  @(posedge CLK);

end
endtask

task reset_dut();

begin

nRST = 1'b0;

@(negedge CLK);

nRST = 1'b1;

@(posedge CLK);


end

endtask


initial begin

  rfif.rsel1 = '0;
  rfif.rsel2 = '0;
  rfif.WEN = '0;
  rfif.wdat = '0;
  rfif.wsel = '0;

  reset_dut();

  // Write unique values to all 32 registers
  for (int i = 0; i < 32; i++) begin
      write_to_reg(i[4:0], 32'h1000 + i, 1'b1);
  end


  for (int i = 0; i < 32; i++) begin
      read_reg(1'b0, i[4:0]);  // check rdat1
      read_reg(1'b1, i[4:0]);  // check rdat2
  end

  // Try to write to 0x0 register

  write_to_reg(5'b0, 32'hFFFF, 1'b1);

  read_reg(1'b0, 5'h00000);

  write_to_reg(5'b00001, 32'hFFFF, 1'b1);

  read_reg(5'b00001, 1'b1);

  reset_dut();

  $finish;

end

endprogram
