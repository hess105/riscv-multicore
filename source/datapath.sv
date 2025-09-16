/*
  Eric Villasenor
  evillase@gmail.com

  datapath contains register file, control, hazard,
  muxes, and glue logic for processor
*/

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
    HALT = 7'b1111111
} instr_opcode;

// data path interface
`include "datapath_cache_if.vh"

// alu op, mips op, and instruction type
`include "cpu_types_pkg.vh"

module datapath (
  input logic CLK, nRST,
  datapath_cache_if.dp dpif
);
  // import types
  import cpu_types_pkg::*;

  // interfaces
  control_unit_if cuif();
  request_unit_if ruif();
  register_file_if rfif();
  alu_file_if auif();
  

  // initializations
  control_unit cu (cuif);
  request_unit ru (CLK, nRST, ruif);
  register_file rf (CLK, nRST, rfif);
  alu_file af (auif);

// #####################
// Immediate Generation
// #####################
word_t immediate;

always_comb begin
    casez (dpif.imemload[6:0])

        // ###################
        // I-Type Instructions
        // ###################
        IType : begin
          immediate = ((dpif.imemload[14:12] == 3'h1) || (dpif.imemload[14:12] == 3'h5)) ? 
                            {27'd0, dpif.imemload[24:20]} :
                            {{20{dpif.imemload[31]}}, dpif.imemload[31:20]};
        end
        // ###################
        // S-Type Instructions
        // ###################
        SType : begin
          immediate = {{20{dpif.imemload[31]}}, dpif.imemload[31:25], dpif.imemload[11:7]};
        end

        // ######################
        // I-Type-LW Instructions
        // ######################
        IType_LW : begin
          immediate = {{20{dpif.imemload[31]}}, dpif.imemload[31:20]};
        end

        // ###################
        // B-Type Instructions
        // ###################
        BType : begin
          // Who the fuck decided on this format
          immediate = {{19{dpif.imemload[31]}}, dpif.imemload[31], dpif.imemload[7], dpif.imemload[30:25], dpif.imemload[11:8], 1'b0};
        end

        // ######################
        // J-Type-JAL Instruction
        // ######################
        JType_JAL : begin
          immediate = {{11{dpif.imemload[31]}}, dpif.imemload[31], dpif.imemload[19:12], dpif.imemload[20], dpif.imemload[30:21], 1'b0};
        end

        // #######################
        // J-Type-JALR Instruction
        // #######################
        JType_JALR : begin
          immediate = {{20{dpif.imemload[31]}}, dpif.imemload[31:20]};

        end

        // ######################
        // U-Type-LUI Instruction
        // ######################
        UType_LUI : begin
          immediate = {dpif.imemload[31:12], 12'b0};
        end

        // ########################
        // U-Type-AUIPC Instruction
        // ########################
        UType_AUIPC : begin
          immediate = {dpif.imemload[31:12], 12'b0};
        end
        default: immediate = 32'd0;
    endcase

end

  // ###############
  // PROGRAM COUNTER
  // ###############

  // pc init
  parameter word_t PC_INIT = 0;

  // program counter shii
  word_t pc, next_pc;
  logic pcEnable;

  // Only allow next PC if ihit and not dhit
  assign pcEnable = dpif.ihit & (~dpif.dhit);

  // Program counter Flip Flopirinio
  always_ff @(posedge CLK, negedge nRST) begin
    if (nRST == 1'b0) begin
      pc <= 32'h0000_0000;
    end else if (pcEnable == 1'b1) begin
      pc <= next_pc;
    end
  end

  logic nextPCSel;

  assign nextPCSel = (((cuif.FlagSel == 3'b000) ? auif.is_zero :
                      (cuif.FlagSel == 3'b001) ? ~auif.is_zero:
                      (cuif.FlagSel == 3'b010) ? (auif.is_neg ^ auif.is_overflow):
                      (cuif.FlagSel == 3'b011) ? ~(auif.is_neg ^ auif.is_overflow):
                      (cuif.FlagSel == 3'b100) ? auif.a < auif.b : ~(auif.a < auif.b)) & cuif.Branch ) | cuif.Jump;

  assign next_pc = (nextPCSel) ? pc + 4 : 
                  (cuif.Jalr) ? rfif.rdat1 + immediate :
                  pc + immediate;

// ##################
// Control Unit Setup
// ##################
assign cuif.instr = dpif.imemload;

// ##############
// REGISTER SETUP
// ##############
assign rfif.rsel1 = dpif.imemload[19:15];
assign rfif.rsel2 = dpif.imemload[24:20];
assign rfif.WEN = cuif.RegWrite;
assign rfif.wsel = dpif.imemload[11:7];
assign rfif.wdat = (cuif.MemToReg) ? auif.out : dpif.dmemload;

// #########
// ALU SETUP
// #########
assign auif.a = (cuif.ALUSrcA == 2'b00) ? rfif.rdat1 :
                (cuif.ALUSrcA == 2'b01) ? immediate :
                (cuif.ALUSrcA == 2'b10) ? pc :
                32'h0000_0000;

assign auif.b = (cuif.ALUSrcB == 2'b0) ? rfif.rdat2 : immediate;

assign auif.aluop = cuif.ALUOp;

// ############
// Request Unit
// ############
assign ruif.MemRead = cuif.MemRead;
assign ruif.MemWrite = cuif.MemWrite;
assign ruif.dhit = dpif.dhit;
assign ruif.ihit = dpif.ihit;

// #############
// Halt Handling
// #############
logic halt, next_halt;

always_ff @(posedge CLK, negedge nRST) begin
  if (nRST == 1'b0) begin
    halt <= 1'b0;
  end else begin
    halt <= next_halt;
  end
end

always_comb begin
  next_halt = halt;


end



endmodule
