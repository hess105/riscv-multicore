  `include "forward_unit_if.vh"
`include "cpu_types_pkg.vh"

typedef enum logic [6:0] {  
    RType = 7'b0110011,
    IType = 7'b0010011,
    IType_LW = 7'b0000011,
    SType = 7'b0100011,
    BType = 7'b1100011,
    JType_JAL = 7'b1101111,
    JType_JALR = 7'b1100111,
    UType_LUI = 7'b0110111,
    UType_AUIPC = 7'b0010111,
    Atomic = 7'b0101111,
    HALT = 7'b1111111
} instr_opcode;

module immediate_generator (
    immgen_if.imgenif imgenif
);

  always_comb begin
    casez (imgenif.instr[6:0])

      // I-Type
      IType: begin
        imgenif.immediate = ((imgenif.instr[14:12] == 3'h1) || (imgenif.instr[14:12] == 3'h5)) ?
                      {27'd0, imgenif.instr[24:20]} :                      // SLLI/SRLI/SRAI (shamt)
                      {{20{imgenif.instr[31]}}, imgenif.instr[31:20]};     // ADDI/XORI/ORI/ANDI/SLTI/SLTIU
      end
      // S-Type
      SType: begin
        imgenif.immediate = {{20{imgenif.instr[31]}}, imgenif.instr[31:25], imgenif.instr[11:7]};
      end
      // I-Type-LW
      IType_LW: begin
        imgenif.immediate = {{20{imgenif.instr[31]}}, imgenif.instr[31:20]};
      end
      // B-Type
      BType: begin
        imgenif.immediate = {{19{imgenif.instr[31]}},imgenif.instr[31], imgenif.instr[7], imgenif.instr[30:25], imgenif.instr[11:8], 1'b0};                  
      end
      // J-Type-JAL
      JType_JAL: begin
        imgenif.immediate = {{11{imgenif.instr[31]}}, imgenif.instr[31], imgenif.instr[19:12], imgenif.instr[20], imgenif.instr[30:21], 1'b0};
      end
      // J-Type-JALR 
      JType_JALR: begin
        imgenif.immediate = {{20{imgenif.instr[31]}}, imgenif.instr[31:20]};
      end
      // U-Type
      UType_LUI, UType_AUIPC: begin
        imgenif.immediate = {imgenif.instr[31:12], 12'b0};
      end
      //LR/SC
      Atomic: begin
        imgenif.immediate = 32'd0;
      end
      default: imgenif.immediate = 32'd0;
    endcase
  end

endmodule
  
  