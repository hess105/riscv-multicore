`include "forward_unit_if.vh"

// Chooses each EX operand: 00 register file value, 01 from MEM, 10 from WB.
// MEM wins because it holds the newer result.
module forward_unit (
  forward_unit_if.fu fuif
);

  function automatic logic [1:0] forward(logic [4:0] rs);
    if (rs != 0 && fuif.RegWrite_mem && fuif.rd_mem == rs) return 2'b01;
    if (rs != 0 && fuif.RegWrite_wb && fuif.rd_wb == rs)   return 2'b10;
    return 2'b00;
  endfunction

  always_comb begin
    fuif.ForwardA = forward(fuif.rs1_ex);
    fuif.ForwardB = forward(fuif.rs2_ex);
  end

endmodule
