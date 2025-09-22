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

// interfaces
`include "datapath_cache_if.vh"
`include "control_unit_if.vh"
`include "request_unit_if.vh"
`include "register_file_if.vh"
`include "alu_file_if.vh"

// Pipeline Registers
`include "if_id_if.vh"
`include "id_ex_if.vh"
`include "ex_mem_if.vh"
`include "mem_wb_if.vh"

// alu op, mips op, and instruction type
`include "cpu_types_pkg.vh"

module datapath (
  input logic CLK, nRST,
  datapath_cache_if.dp dpif
);
  import cpu_types_pkg::*;

  // Interfaces
  control_unit_if cuif();
  request_unit_if ruif();
  register_file_if rfif();
  alu_file_if auif();

  if_id_if ifid();
  id_ex_if idex();
  ex_mem_if exme();
  mem_wb_if mewb();
  
  // Instantiations
  control_unit  cu (cuif);
  request_unit  ru (CLK, nRST, ruif);
  register_file rf (CLK, nRST, rfif);
  alu_file      af (auif);

  if_id FET (CLK, nRST, ifid);
  id_ex DEC (CLK, nRST, idex);
  ex_mem EXE (CLK, nRST, exme);
  mem_wb MEM (CLK, nRST, mewb);

  // Immediate Generation
  word_t immediate;

  always_comb begin
    casez (dpif.imemload[6:0])
      // I-Type
      IType: begin
        immediate = ((dpif.imemload[14:12] == 3'h1) || (dpif.imemload[14:12] == 3'h5)) ?
                      {27'd0, dpif.imemload[24:20]} :                      // SLLI/SRLI/SRAI (shamt)
                      {{20{dpif.imemload[31]}}, dpif.imemload[31:20]};     // ADDI/XORI/ORI/ANDI/SLTI/SLTIU
      end
      // S-Type
      SType: begin
        immediate = {{20{dpif.imemload[31]}}, dpif.imemload[31:25], dpif.imemload[11:7]};
      end
      // I-Type-LW
      IType_LW: begin
        immediate = {{20{dpif.imemload[31]}}, dpif.imemload[31:20]};
      end
      // B-Type
      BType: begin
        immediate = {{19{dpif.imemload[31]}},dpif.imemload[31], dpif.imemload[7], dpif.imemload[30:25], dpif.imemload[11:8], 1'b0};                  
      end
      // J-Type-JAL
      JType_JAL: begin
        immediate = {{11{dpif.imemload[31]}}, dpif.imemload[31], dpif.imemload[19:12], dpif.imemload[20], dpif.imemload[30:21], 1'b0};
      end
      // J-Type-JALR 
      JType_JALR: begin
        immediate = {{20{dpif.imemload[31]}}, dpif.imemload[31:20]};
      end
      // U-Type
      UType_LUI, UType_AUIPC: begin
        immediate = {dpif.imemload[31:12], 12'b0};
      end
      default: immediate = 32'd0;
    endcase
  end

  // PROGRAM COUNTER
  parameter word_t PC_INIT = '0;

  word_t pc, next_pc;
  logic  pcEnable;

  assign pcEnable = dpif.ihit & (~dpif.dhit) & (~dpif.halt);

  // Flipflorinio
  always_ff @(posedge CLK, negedge nRST) begin
    if (nRST == 1'b0) begin
       pc <= PC_INIT;
    end else if (pcEnable == 1'b1) begin
      pc <= next_pc;
    end
  end

  word_t pc_plus_4, br_target, jal_target, jalr_target_temp, jalr_target;
  logic  branch_taken;

  assign pc_plus_4 = pc + 32'd4; // pc+4
  assign br_target = pc + immediate; // pc+imm [b-type]
  assign jal_target = pc + immediate; // pc+umm [jal]

  assign jalr_target_temp = (rfif.rdat1 + immediate); // (rs1 + imm)
  assign jalr_target = {jalr_target_temp[31:1], 1'b0};

  // BRANCHES
  always_comb begin
    unique case (cuif.FlagSel)
      3'b000: branch_taken =  auif.is_zero; // BEQ
      3'b001: branch_taken = ~auif.is_zero; // BNE
      3'b010: branch_taken =  (auif.is_neg ^ auif.is_overflow); // BLT
      3'b011: branch_taken = ~(auif.is_neg ^ auif.is_overflow); // BGE
      3'b100: branch_taken =  (rfif.rdat1 < rfif.rdat2); // BLTU
      3'b101: branch_taken = ~(rfif.rdat1 < rfif.rdat2); // BGEU
      default: branch_taken = 1'b0; // default no takey
    endcase
    branch_taken = cuif.Branch & branch_taken;
  end

  always_comb begin
    if (branch_taken) begin
      next_pc = br_target;
    end else if (cuif.Jump & cuif.Jalr)begin
      next_pc = jalr_target;
    end else if (cuif.Jump) begin 
      next_pc = jal_target;
    end else begin 
      next_pc = pc_plus_4; 
    end
  end

  // Control Unit Connections
  assign cuif.instr  = dpif.imemload;

  // Register File Connections
  assign rfif.rsel1 = dpif.imemload[19:15];
  assign rfif.rsel2 = dpif.imemload[24:20];
  assign rfif.wsel = dpif.imemload[11:7];

  always_comb begin

    // WEN
    if (cuif.MemToReg) begin
      // Write from memory
      rfif.WEN = (cuif.RegWrite & dpif.dhit);
    end else begin
      // Write from ALU
      rfif.WEN = (cuif.RegWrite & dpif.ihit);
    end

    // WDAT
    if ((cuif.PcToReg == 1'b1)) begin
      rfif.wdat = pc + 4;
    end else if (cuif.MemToReg == 1'b1) begin
      rfif.wdat = dpif.dmemload;
    end else begin
      rfif.wdat = auif.out;
    end
  end

  // ALU hookup
  assign auif.a = (cuif.ALUSrcA == 2'b00) ? rfif.rdat1 :
                  (cuif.ALUSrcA == 2'b01) ? immediate :
                  (cuif.ALUSrcA == 2'b10) ? pc : 32'h0000_0000;

  assign auif.b = (cuif.ALUSrcB == 1'b0) ? rfif.rdat2 : immediate;

  assign auif.aluop = cuif.ALUOp;

  // Request Unit
  assign ruif.dREN = cuif.MemRead;
  assign ruif.dWEN = cuif.MemWrite;
  assign ruif.dhit = dpif.dhit;
  assign ruif.ihit = dpif.ihit;

  assign dpif.dmemREN = ruif.dmemREN;
  assign dpif.dmemWEN = ruif.dmemWEN;
  assign dpif.dmemstore = rfif.rdat2;
  assign dpif.dmemaddr = auif.out;

  // HALT handling
  logic next_halt;

  always_ff @(posedge CLK, negedge nRST) begin
    if (nRST == 1'b0) begin
      dpif.halt <= 1'b0;
    end else begin
      dpif.halt <= next_halt;
    end
  end

  always_comb begin
    next_halt = cuif.halt;
  end

  assign dpif.imemREN  = ~dpif.halt;
  assign dpif.imemaddr = pc;

endmodule
