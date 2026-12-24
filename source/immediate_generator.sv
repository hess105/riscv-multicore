/*
  Sign-extended immediate for each instruction format.
  lr/sc and R-type have none and produce 0.
*/
`include "immediate_generator_if.vh"
`include "cpu_types_pkg.vh"

module immediate_generator (
  immgen_if.imgenif imgenif
);
  import cpu_types_pkg::*;

  word_t i;
  assign i = imgenif.instr;

  always_comb begin
    case (i[6:0])
      ITYPE, ITYPE_LW, JALR:  // shifts only use the low 5 bits, taken care of by the ALU
        imgenif.immediate = {{20{i[31]}}, i[31:20]};
      STYPE:
        imgenif.immediate = {{20{i[31]}}, i[31:25], i[11:7]};
      BTYPE:
        imgenif.immediate = {{20{i[31]}}, i[7], i[30:25], i[11:8], 1'b0};
      JAL:
        imgenif.immediate = {{12{i[31]}}, i[19:12], i[20], i[30:21], 1'b0};
      LUI, AUIPC:
        imgenif.immediate = {i[31:12], 12'b0};
      default:
        imgenif.immediate = '0;
    endcase
  end

endmodule
