/*
  Eric Villasenor
  evillase@gmail.com

  datapath contains register file, control, hazard,
  muxes, and glue logic for processor
*/

// interfaces
`include "datapath_cache_if.vh"
`include "control_unit_if.vh"
`include "register_file_if.vh"
`include "alu_file_if.vh"
`include "program_counter_if.vh"
`include "immediate_generator_if.vh"
`include "forward_unit_if.vh"
`include "hazard_unit_if.vh"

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

  // ##################
  // Define Interfaces
  // ##################

  control_unit_if cuif();
  register_file_if rfif();
  alu_file_if auif();
  program_counter_if pcif();
  immgen_if igif();

  if_id_if ifid();
  id_ex_if idex();
  ex_mem_if exme();
  mem_wb_if mewb();

  hazard_unit_if huif();
  forward_unit_if fuif();
  
  // #############
  // Setup Modules
  // ##############

  control_unit  cu (cuif);
  register_file rf (CLK, nRST, rfif);
  alu_file af (auif);
  program_counter pc (CLK, nRST, pcif);
  immediate_generator ig (igif);

  if_id FET (CLK, nRST, ifid);
  id_ex DEC (CLK, nRST, idex);
  ex_mem EXE (CLK, nRST, exme);
  mem_wb MEM (CLK, nRST, mewb);

  hazard_unit HAZ (huif);
  forward_unit FOR (fuif);

  // ####################################
  // Define Parameters and Logic Signals
  // ####################################

  parameter word_t PC_INIT = '0;

  //logic jumping; // this logic signal defines if we need to flush
  word_t rdat1_forward; // intermediate signal for forwarding muxes
  word_t rdat2_forward; // intermediate signal for forwarding muxes

  // ##############################
  // ##############################
  // END SETUP ITEMS
  // BEGIN LOGIC SECTION
  // ##############################
  // ##############################

  // ##############################
  // PIPELINE REGISTER ASSIGNMENTS
  // ##############################
  
  // IF-ID
  assign ifid.instr_in = dpif.imemload;
  assign ifid.pc_in = pcif.pc;
  assign ifid.halt_in = dpif.halt;

  // ID-EX
  assign idex.halt_in = ifid.halt_out | cuif.halt;
  assign idex.pc_in = ifid.pc_out;
  assign idex.instr_in = ifid.instr_out;
  assign idex.imm_in = igif.immediate;

  assign idex.rd_in = ifid.instr_out[11:7];
  assign idex.rs1_in = ifid.instr_out[19:15];
  assign idex.rs2_in = ifid.instr_out[24:20];

  assign idex.rdat1_in = rfif.rdat1;
  assign idex.rdat2_in = rfif.rdat2;

  assign idex.RegWrite_in = (huif.NOP) ? 1'b0 : cuif.RegWrite;
  assign idex.MemToReg_in = cuif.MemToReg;
  assign idex.MemRead_in = (huif.NOP) ? 1'b0 : cuif.MemRead;
  assign idex.MemWrite_in = (huif.NOP) ? 1'b0 : cuif.MemWrite;
  assign idex.PcToReg_in = cuif.PcToReg;
  assign idex.Jump_in = cuif.Jump;
  assign idex.Jalr_in = cuif.Jalr;
  assign idex.Branch_in = cuif.Branch;
  assign idex.ALUOp_in = cuif.ALUOp;
  assign idex.FlagSel_in = cuif.FlagSel;
  assign idex.ALUSrcA_in = cuif.ALUSrcA;
  assign idex.ALUSrcB_in = cuif.ALUSrcB;

  assign idex.br_target_in = ifid.pc_out + igif.immediate;
  assign idex.jal_target_in = ifid.pc_out + igif.immediate;

  // Moved calculation to EX Stage
  //word_t jalr_target_temp;
  //assign jalr_target_temp = (rfif.rdat1 + idex.imm_out); // (rs1 + imm)
  //assign idex.jalr_target_in = {jalr_target_temp[31:1], 1'b0};

  // EX-MEM
  assign exme.halt_in = idex.halt_out;

  assign exme.pc_in = idex.pc_out;
  assign exme.instr_in = idex.instr_out;
  assign exme.ALUOut_in = auif.out;
  assign exme.rdat2_in = rdat2_forward;
  assign exme.rd_in = idex.rd_out;

  assign exme.RegWrite_in = idex.RegWrite_out;
  assign exme.MemToReg_in = idex.MemToReg_out;
  assign exme.MemRead_in = idex.MemRead_out;
  assign exme.MemWrite_in = idex.MemWrite_out;
  assign exme.PcToReg_in = idex.PcToReg_out;

  assign exme.Jump_in = idex.Jump_out;
  assign exme.Jalr_in = idex.Jalr_out;
  assign exme.Branch_in = idex.Branch_out;

  assign exme.br_target_in = idex.br_target_out;
  assign exme.jal_target_in = idex.jal_target_out;

  word_t jalr_target_temp;
  assign jalr_target_temp = (rdat1_forward + idex.imm_out); // (rs1 + imm)
  assign exme.jalr_target_in = {jalr_target_temp[31:1], 1'b0};

  // MEM-WB
  assign mewb.halt_in = exme.halt_out;
  assign mewb.pc_in = exme.pc_out;
  assign mewb.instr_in = exme.instr_out;
  assign mewb.rd_in = exme.rd_out;
  assign mewb.ALUOut_in = exme.ALUOut_out;
  assign mewb.dmem_in = dpif.dmemload;
  assign mewb.RegWrite_in = exme.RegWrite_out;
  assign mewb.MemToReg_in = exme.MemToReg_out;
  assign mewb.PcToReg_in = exme.PcToReg_out;

  // #################################
  // END PIPELINE REGISTER ASSIGNMENTS
  // #################################

  // ####################
  // Immediate Generator
  // ####################

  assign igif.instr = ifid.instr_out;

  // ###############
  // PC Logic Stuff
  // ###############

  assign pcif.PC_INIT = PC_INIT;

  // ########################
  // HAZARD UNIT CONNECTIONS
  // ########################

  assign huif.instr = ifid.instr_out;
  assign huif.rd = idex.rd_out;
  assign huif.MemRead = idex.MemRead_out;
  assign huif.Jump = exme.Jump_out;
  assign huif.Jalr = exme.Jalr_out;
  assign huif.Branch = exme.Branch_out;
  assign huif.branch_taken = exme.Branch_Taken_out;

  logic all_stall;
  assign all_stall = (exme.MemRead_out || exme.MemWrite_out) && ~dpif.dhit;

  assign pcif.pcEN = huif.PCWrite & dpif.ihit & ~all_stall & ~dpif.halt;

  // ############################
  // FORWARDING UNIT CONNECTIONS
  // ############################

  assign fuif.rs1_ex = idex.rs1_out;
  assign fuif.rs2_ex = idex.rs2_out;
  
  assign fuif.rd_mem = exme.rd_out;
  assign fuif.rd_wb = mewb.rd_out;

  assign fuif.RegWrite_mem = exme.RegWrite_out;
  assign fuif.RegWrite_wb = mewb.RegWrite_out;

  // #############################################################
  // Compute Branch Selection Flag and Next_PC Logic and Flushing
  // [Performed in Execution Stage and passed along to Mem Stage]
  // #############################################################
  always_comb begin
    unique case (idex.FlagSel_out)
      3'b000: exme.Branch_Taken_in =  auif.is_zero; // BEQ
      3'b001: exme.Branch_Taken_in = ~auif.is_zero; // BNE
      3'b010: exme.Branch_Taken_in =  (auif.is_neg ^ auif.is_overflow); // BLT
      3'b011: exme.Branch_Taken_in = ~(auif.is_neg ^ auif.is_overflow); // BGE
      3'b100: exme.Branch_Taken_in =  (auif.a < auif.b); // BLTU
      3'b101: exme.Branch_Taken_in = ~(auif.a < auif.b); // BGEU
      default: exme.Branch_Taken_in = 1'b0; // default no take
    endcase
  end

  // We know if any of these occur, we need to flush IFID IDEX and EXME
  //always_comb begin
  //  if (exme.Branch_Taken_out && exme.Branch_out) begin
  //    pcif.next_pc = exme.br_target_out;
  //    jumping = 1'b1;
  //  end else if (exme.Jalr_out) begin
  //    pcif.next_pc = exme.jalr_target_out;
  //    jumping = 1'b1;
  //  end else if (exme.Jump_out) begin 
  //    pcif.next_pc = exme.jal_target_out;
  //    jumping = 1'b1;
  //  end else begin
  //    pcif.next_pc = pcif.pc + 32'd4;
  //    jumping = 1'b0;
  //  end
  //end

  assign pcif.next_pc = (huif.next_pc_mux == 2'b00) ? pcif.pc + 32'd4:
                        (huif.next_pc_mux == 2'b01) ? exme.br_target_out:
                        (huif.next_pc_mux == 2'b10) ? exme.jal_target_out:
                                                      exme.jalr_target_out;

  // ########################
  // Control Unit Connection
  // ########################
  assign cuif.instr  = ifid.instr_out;

  // ##########################
  // Regsiter File Connections
  // ##########################

  assign rfif.rsel1 = ifid.instr_out[19:15];
  assign rfif.rsel2 = ifid.instr_out[24:20];
  assign rfif.wsel = mewb.rd_out;

  assign rfif.WEN = mewb.RegWrite_out;

  assign rfif.wdat = ((mewb.PcToReg_out == 1'b1) & (mewb.MemToReg_out == 1'b0)) ? mewb.pc_out + 4:
                     (mewb.MemToReg_out == 1'b1) ? mewb.dmem_out:
                     mewb.ALUOut_out;

  //always_comb begin
  //  if ((mewb.PcToReg_out == 1'b1)) begin
  //    rfif.wdat = mewb.pc_out + 4;
  //  end else if (mewb.MemToReg_out == 1'b1) begin
  //    rfif.wdat = mewb.dmem_out;
  //  end else begin
  //    rfif.wdat = mewb.ALUOut_out;
  //  end
  //end

  // ##############################
  // END Register File Connections
  // ##############################

  // ################
  // ALU Connections
  // ################

  // assign auif.a = (fuif.ForwardA == 2'b01) ? exme.ALUOut_out : // Fowarding ALU
  //                 (fuif.ForwardA == 2'b10) ? rfif.wdat : // Forwarding Memory ELSE Normal Operation
  //                 (idex.ALUSrcA_out == 2'b00) ? idex.rdat1_out :
  //                 (idex.ALUSrcA_out == 2'b01) ? idex.imm_out :
  //                 (idex.ALUSrcA_out == 2'b10) ? idex.pc_out : 
  //                 32'h0000_0000;

  always_comb begin
    case (fuif.ForwardA)
      2'b01: rdat1_forward = exme.ALUOut_out;
      2'b10: rdat1_forward = rfif.wdat;
      default: rdat1_forward = idex.rdat1_out;
    endcase

    case (idex.ALUSrcA_out)
      2'b00: auif.a = rdat1_forward;
      2'b01: auif.a = idex.imm_out;
      2'b10: auif.a = idex.pc_out;
      default: auif.a = 32'h0000_0000;
    endcase
  end
  
  always_comb begin
    // if ((idex.instr_out[6:0] == 7'b0110011) || (idex.instr_out[6:0] == 7'b1100011)) begin
    //   auif.b = (fuif.ForwardB == 2'b01) ? exme.ALUOut_out : // Fowarding ALU
    //               (fuif.ForwardB == 2'b10) ? rfif.wdat : // Forwarding Memory ELSE Normal Operation
    //               (idex.ALUSrcB_out == 1'b0) ? idex.rdat2_out : idex.imm_out;
    // end else begin
    //   auif.b = (idex.ALUSrcB_out == 1'b0) ? idex.rdat2_out : idex.imm_out;
    // end
    case (fuif.ForwardB)
      2'b01: rdat2_forward = exme.ALUOut_out;
      2'b10: rdat2_forward = rfif.wdat;
      default: rdat2_forward = idex.rdat2_out;
    endcase

    case (idex.ALUSrcB_out)
      1'b0: auif.b = rdat2_forward;
      1'b1: auif.b = idex.imm_out;
    endcase
  end

  //assign auif.b = (fuif.ForwardB == 2'b01) ? exme.ALUOut_out : // Fowarding ALU
  //                (fuif.ForwardB == 2'b10) ? rfif.wdat : // Forwarding Memory ELSE Normal Operation
  //                (idex.ALUSrcB_out == 1'b0) ? idex.rdat2_out : 
  //                idex.imm_out;

  assign auif.aluop = idex.ALUOp_out;

  // ####################
  // END ALU Connections
  // ####################

  // ##########################
  // FLUSH and ENABLE Controls
  // ##########################

  assign ifid.enable = ~all_stall & ~(ifid.halt_out) & huif.ifidWEN;
  assign ifid.flush = huif.jumping;

  assign idex.enable = ~all_stall & ~(idex.halt_out);
  assign idex.flush = huif.jumping;

  assign exme.enable = ~(exme.halt_out) & (dpif.dhit || ~(exme.MemRead_out || exme.MemWrite_out));
  assign exme.flush = huif.jumping;

  assign mewb.enable = ~(mewb.halt_out);
  assign mewb.flush = 1'b0;

  //assign ifid.enable = idex.enable || dpif.ihit;
  //assign ifid.flush = 1'b0;
  //assign idex.enable = exme.enable;
  //assign idex.flush = 1'b0;
  //assign exme.enable = dpif.dhit || ~(exme.MemRead_out || exme.MemWrite_out);
  //assign exme.flush = 1'b0;
  //assign mewb.enable = 1'b1;
  //assign mewb.flush = 1'b0;

  // ##############################
  // END FLUSH and ENABLE Controls
  // ##############################

  // ###############################
  // Memory Control and Assignments
  // ###############################

  assign dpif.dmemREN = exme.MemRead_out;
  assign dpif.dmemWEN = exme.MemWrite_out;
  assign dpif.dmemstore = exme.rdat2_out;
  assign dpif.dmemaddr = exme.ALUOut_out;

  // ##############
  // HALT Handling
  // ##############

  logic next_halt;

  always_ff @(posedge CLK, negedge nRST) begin
    if (nRST == 1'b0) begin
      dpif.halt <= 1'b0;
    end else begin
      dpif.halt <= next_halt;
    end
  end

  always_comb begin
    next_halt = mewb.halt_out | dpif.halt;
  end

  assign dpif.imemREN  = (~dpif.halt);
  assign dpif.imemaddr = pcif.pc;

  // ##################
  // END HALT Handling
  // ##################


endmodule
