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
  register_file_if rfif();
  alu_file_if auif();

  if_id_if ifid();
  id_ex_if idex();
  ex_mem_if exme();
  mem_wb_if mewb();

  hazard_unit_if huif();
  
  // Instantiations
  control_unit  cu (cuif);
  register_file rf (CLK, nRST, rfif);
  alu_file      af (auif);

  if_id FET (CLK, nRST, ifid);
  id_ex DEC (CLK, nRST, idex);
  ex_mem EXE (CLK, nRST, exme);
  mem_wb MEM (CLK, nRST, mewb);

  hazard_unit HAZ (huif);

  // Signal Declarations
  word_t pc, next_pc;
  logic  pcEnable;
  word_t immediate;

  // PIPELINE REGISTER ASSIGNMENTS
  
  // IF-ID
  assign ifid.instr_in = dpif.imemload;
  assign ifid.pc_in = pc;

  // ID-EX
  assign idex.pc_in = ifid.pc_out;
  assign idex.instr_in = ifid.instr_out;
  assign idex.imm_in = immediate;

  assign idex.rd_in = ifid.instr_out[11:7];
  assign idex.rs1_in = ifid.instr_out[19:15];
  assign idex.rs2_in = ifid.instr_out[24:20];

  assign idex.rdat1_in = rfif.rdat1;
  assign idex.rdat2_in = rfif.rdat2;

  assign idex.RegWrite_in = (huif.NOP) ? 1'b0 : cuif.RegWrite;
  assign idex.MemToReg_in = cuif.MemToReg;
  assign idex.MemRead_in = cuif.MemRead;
  assign idex.MemWrite_in = (huif.NOP) ? 1'b0 : cuif.MemWrite;
  assign idex.PcToReg_in = cuif.PcToReg;
  assign idex.Jump_in = cuif.Jump;
  assign idex.Jalr_in = cuif.Jalr;
  assign idex.Branch_in = cuif.Branch;
  assign idex.ALUOp_in = cuif.ALUOp;
  assign idex.FlagSel_in = cuif.FlagSel;
  assign idex.ALUSrcA_in = cuif.ALUSrcA;
  assign idex.ALUSrcB_in = cuif.ALUSrcB;

  // EX-MEM
  assign exme.pc_in = idex.pc_out;
  assign exme.ALUOut_in = auif.out;
  assign exme.rdat2_in = idex.rdat2_out;
  assign exme.rd_in = idex.rd_out;

  assign exme.RegWrite_in = idex.RegWrite_out;
  assign exme.MemToReg_in = idex.MemToReg_out;
  assign exme.MemRead_in = idex.MemRead_out;
  assign exme.MemWrite_in = idex.MemWrite_out;
  assign exme.PcToReg_in = idex.PcToReg_out;

  assign exme.Jump_in = idex.Jump_out;
  assign exme.Jalr_in = idex.Jalr_out;
  assign exme.Branch_in = idex.Branch_out;

  // MEM-WB
  assign mewb.pc_in = exme.pc_out;
  assign mewb.rd_in = exme.rd_out;
  assign mewb.ALUOut_in = exme.ALUOut_out;
  assign mewb.dmem_in = dpif.dmemload;
  assign mewb.RegWrite_in = exme.RegWrite_out;
  assign mewb.MemToReg_in = exme.MemToReg_out;
  assign mewb.PcToReg_in = exme.PcToReg_out;

  // Hazard Unit
  assign huif.instr = ifid.instr_out;
  assign huif.rd = idex.rd_out;
  assign huif.MemRead = idex.MemRead_out;

  // Immediate Generation
  always_comb begin
    casez (ifid.instr_out[6:0])
      // I-Type
      IType: begin
        immediate = ((ifid.instr_out[14:12] == 3'h1) || (ifid.instr_out[14:12] == 3'h5)) ?
                      {27'd0, ifid.instr_out[24:20]} :                      // SLLI/SRLI/SRAI (shamt)
                      {{20{ifid.instr_out[31]}}, ifid.instr_out[31:20]};     // ADDI/XORI/ORI/ANDI/SLTI/SLTIU
      end
      // S-Type
      SType: begin
        immediate = {{20{ifid.instr_out[31]}}, ifid.instr_out[31:25], ifid.instr_out[11:7]};
      end
      // I-Type-LW
      IType_LW: begin
        immediate = {{20{ifid.instr_out[31]}}, ifid.instr_out[31:20]};
      end
      // B-Type
      BType: begin
        immediate = {{19{ifid.instr_out[31]}},ifid.instr_out[31], ifid.instr_out[7], ifid.instr_out[30:25], ifid.instr_out[11:8], 1'b0};                  
      end
      // J-Type-JAL
      JType_JAL: begin
        immediate = {{11{ifid.instr_out[31]}}, ifid.instr_out[31], ifid.instr_out[19:12], ifid.instr_out[20], ifid.instr_out[30:21], 1'b0};
      end
      // J-Type-JALR 
      JType_JALR: begin
        immediate = {{20{ifid.instr_out[31]}}, ifid.instr_out[31:20]};
      end
      // U-Type
      UType_LUI, UType_AUIPC: begin
        immediate = {ifid.instr_out[31:12], 12'b0};
      end
      default: immediate = 32'd0;
    endcase
  end

  logic all_stall;
  assign all_stall = (exme.MemRead_Out || exme.MemWrite_out) && ~dpif.dhit;

  // PROGRAM COUNTER
  parameter word_t PC_INIT = '0;

  assign pcEnable = dpif.ihit & ~all_stall & ~dpif.halt;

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
  assign br_target = idex.pc_out + idex.imm_out; // pc+imm [b-type]
  assign jal_target = idex.pc_out + idex.imm_out; // pc+umm [jal]

  assign jalr_target_temp = (idex.rdat1_out + idex.imm_out); // (rs1 + imm)
  assign jalr_target = {jalr_target_temp[31:1], 1'b0};

  // BRANCHES
  always_comb begin
    unique case (idex.FlagSel_out)
      3'b000: branch_taken =  auif.is_zero; // BEQ
      3'b001: branch_taken = ~auif.is_zero; // BNE
      3'b010: branch_taken =  (auif.is_neg ^ auif.is_overflow); // BLT
      3'b011: branch_taken = ~(auif.is_neg ^ auif.is_overflow); // BGE
      3'b100: branch_taken =  (auif.a < auif.b); // BLTU
      3'b101: branch_taken = ~(auif.a < auif.b); // BGEU
      default: branch_taken = 1'b0; // default no takey
    endcase
    branch_taken = exme.Branch_out & branch_taken;
  end

  always_comb begin
    if (branch_taken) begin
      next_pc = br_target;
    end else if (idex.Jump_out & idex.Jalr_out)begin
      next_pc = jalr_target;
    end else if (idex.Jump_out) begin 
      next_pc = jal_target;
    end else begin 
      next_pc = pc_plus_4; 
    end
  end

  // Control Unit Connections
  assign cuif.instr  = ifid.instr_out;

  // Register File Connections
  assign rfif.rsel1 = ifid.instr_out[19:15];
  assign rfif.rsel2 = ifid.instr_out[24:20];
  assign rfif.wsel = mewb.rd_out;

  always_comb begin

    // WEN
    rfif.WEN = mewb.RegWrite_out;

    // WDAT
    if ((mewb.PcToReg_out == 1'b1)) begin
      rfif.wdat = mewb.pc_out + 4;
    end else if (mewb.MemToReg_out == 1'b1) begin
      rfif.wdat = mewb.dmem_out;
    end else begin
      rfif.wdat = mewb.ALUOut_out;
    end
  end

  // ALU hookup
  assign auif.a = (idex.ALUSrcA_out == 2'b00) ? idex.rdat1_out :
                  (idex.ALUSrcA_out == 2'b01) ? idex.imm_out :
                  (idex.ALUSrcA_out == 2'b10) ? idex.pc_out : 32'h0000_0000;

  assign auif.b = (idex.ALUSrcB_out == 1'b0) ? idex.rdat2_out : idex.imm_out;

  assign auif.aluop = idex.ALUOp_out;

  // Etc

  logic redir;
  assign redir = branch_taken || idex.Jump_out;

  // Enable and Flush for Pipelines

  assign ifid.enable = ~all_stall & ~dpif.halt;
  assign ifid.flush = redir;

  assign idex.enable = ~all_stall & ~dpif.halt;
  assign idex.flush = redir;

  assign exme.enable = ~dpif.halt & (dpif.dhit || ~(exme.MemRead_out || exme.MemWrite_out));
  assign exme.flush = redir;

  assign mewb.enable = ~dpif.halt;
  assign mewb.flush = 1'b0;

  //assign ifid.enable = idex.enable || dpif.ihit;
  //assign ifid.flush = 1'b0;
  //assign idex.enable = exme.enable;
  //assign idex.flush = 1'b0;
  //assign exme.enable = dpif.dhit || ~(exme.MemRead_out || exme.MemWrite_out);
  //assign exme.flush = 1'b0;
  //assign mewb.enable = 1'b1;
  //assign mewb.flush = 1'b0;

  // Control Logic for Data Memory
  assign dpif.dmemREN = exme.MemRead_out;
  assign dpif.dmemWEN = exme.MemWrite_out;
  assign dpif.dmemstore = exme.rdat2_out;
  assign dpif.dmemaddr = exme.ALUOut_out;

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
    next_halt = cuif.halt ? 1'b1 : dpif.halt;
  end

  assign dpif.imemREN  = (~dpif.halt);
  assign dpif.imemaddr = pc;


endmodule
