`timescale 1ns / 10ps
`include "alu_file_if.vh"
`include "cpu_types_pkg.vh"

module alu_file (
  alu_file_if.af afif
);
  import cpu_types_pkg::*;

  always_comb begin
    case (afif.aluop)
      ALU_SLL:  afif.out = afif.a << afif.b[4:0];
      ALU_SRL:  afif.out = afif.a >> afif.b[4:0];
      ALU_SRA:  afif.out = $signed(afif.a) >>> afif.b[4:0];
      ALU_ADD:  afif.out = afif.a + afif.b;
      ALU_SUB:  afif.out = afif.a - afif.b;
      ALU_AND:  afif.out = afif.a & afif.b;
      ALU_OR:   afif.out = afif.a | afif.b;
      ALU_XOR:  afif.out = afif.a ^ afif.b;
      ALU_SLT:  afif.out = {31'b0, $signed(afif.a) < $signed(afif.b)};
      ALU_SLTU: afif.out = {31'b0, afif.a < afif.b};
      default:  afif.out = '0;
    endcase

    // Flags (the pipeline compares operands directly and does not use these)
    case (afif.aluop)
      ALU_ADD: afif.is_overflow = (afif.a[31] == afif.b[31]) && (afif.a[31] != afif.out[31]);
      ALU_SUB: afif.is_overflow = (afif.a[31] != afif.b[31]) && (afif.a[31] != afif.out[31]);
      default: afif.is_overflow = 1'b0;
    endcase
    afif.is_zero = afif.out == '0;
    afif.is_neg  = afif.out[31];
  end

endmodule
