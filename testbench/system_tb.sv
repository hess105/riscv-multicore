/*
  Eric Villasenor
  evillase@gmail.com

  system test bench, for connected processor (datapath+cache)
  and memory (ram).

*/

// interface
`include "system_if.vh"

// types
`include "cpu_types_pkg.vh"

// mapped timing needs this. 1ns is too fast
`timescale 1 ns / 1 ns

module system_tb;
  // clock period
  parameter PERIOD = 20;

  // signals
  logic CLK = 1, nRST;
  logic [31:0] dbg_data_out_tb;
  logic [13:0] dbg_addr_tb;

  // clock
  always #(PERIOD/2) CLK++;

  // interface
  system_if syif();

  // test program
  test                                PROG (CLK,nRST,syif,dbg_addr_tb,dbg_data_out_tb);

  // dut
`ifdef VIVADO_MAPPED
  system DUT (
    .CLK(CLK),
    .nRST(nRST),
    .\syif\.halt (syif.halt),
    .\syif\.addr (syif.addr),
    .\syif\.store (syif.store),
    .\syif\.REN (syif.REN),
    .\syif\.WEN (syif.WEN),
    .\syif\.tbCTRL (syif.tbCTRL),
    .\syif\.load (syif.load),
    .dbg_addr(dbg_addr_tb),
    .dbg_data_out(dbg_data_out_tb)
  );
`elsif MAPPED
  system                              DUT (,,,,//for altera debug ports
    CLK,
    nRST,
    syif.halt,
    syif.load,
    syif.addr,
    syif.store,
    syif.REN,
    syif.WEN,
    syif.tbCTRL,
    dbg_addr_tb,
    dbg_data_out_tb
  );
`else
  system DUT (CLK,nRST,syif,dbg_addr_tb,dbg_data_out_tb);
  // CPU Tracker. Uncomment and change signal names to enable.
  /*
  cpu_tracker_pipeline #(.CPUID(1)) cpu_track0 (
    // CLK in datapath
    
    .CLK(DUT.CPU.DP0.CLK),
    // MEMWB latch stall signal (or ~enable)
    .memwb_latch_stall((~DUT.CPU.DP0.mewb.halt_out) & (~DUT.CPU.DP0.all_stall)),
    // funct3 bits, brought to WB stage
    .funct3(DUT.CPU.DP0.mewb.instr_out[14:12]),
    // funct7 bits, brought to WB stage
    .funct7(DUT.CPU.DP0.mewb.instr_out[31:25]),
    // opcode bits, brought to WB stage
    .opcode(DUT.CPU.DP0.mewb.instr_out[6:0]),
    // rsel1 bits, brought to WB stage
    .rsel1(DUT.CPU.DP0.mewb.instr_out[19:15]),
    // rsel2 bits, brought to WB stage
    .rsel2(DUT.CPU.DP0.mewb.instr_out[24:20]),
    // wsel bits, brought to WB stage
    .wsel(DUT.CPU.DP0.mewb.instr_out[11:7]),
    // 32-bit instruction, brought to WB stage
    .instr(DUT.CPU.DP0.mewb.instr_out),
    // PC for this instruction, brought to WB stage
    .pc(DUT.CPU.DP0.mewb.pc_out),
    // next PC to go to after this instruction, brought to WB stage
    .next_pc(DUT.CPU.DP0.mewb.next_pc_out),
    // target PC for this instruction. Branches and JAL: PC + imm32; JALR: R[rs] + imm32, brought to WB stage
    .branch_jump_target_pc(DUT.CPU.DP0.mewb.target_raw_out),
    // 32-bit decoded immediate, brought to WB stage
    .imm32(DUT.CPU.DP0.mewb.imm_out),
    // upper 20 bits as used by U-Type instructions (LUI, AUIPC), brought to WB stage. Can be the upper 20 bits of your decoded imm32 if your pipeline does this already.
    .utype_upper20(DUT.CPU.DP0.mewb.imm_out[31:12]),
    // 32-bit wdat to register file
    .reg_file_wdat(DUT.CPU.DP0.rfif.wdat),
    // 32-bit data memory address, brought to WB stage
    .data_mem_addr(DUT.CPU.DP0.mewb.dmemaddr_out),
    // 32-bit data memory store value, brought to WB stage
    .data_mem_store(DUT.CPU.DP0.mewb.dmemstore_out)
  );

  cpu_tracker_pipeline #(.CPUID(2)) cpu_track1 (
    // CLK in datapath
    .CLK(DUT.CPU.DP1.CLK),
    // MEMWB latch stall signal (or ~enable)
    .memwb_latch_stall((~DUT.CPU.DP1.mewb.halt_out) & (~DUT.CPU.DP1.all_stall)),
    // funct3 bits, brought to WB stage
    .funct3(DUT.CPU.DP1.mewb.instr_out[14:12]),
    // funct7 bits, brought to WB stage
    .funct7(DUT.CPU.DP1.mewb.instr_out[31:25]),
    // opcode bits, brought to WB stage
    .opcode(DUT.CPU.DP1.mewb.instr_out[6:0]),
    // rsel1 bits, brought to WB stage
    .rsel1(DUT.CPU.DP1.mewb.instr_out[19:15]),
    // rsel2 bits, brought to WB stage
    .rsel2(DUT.CPU.DP1.mewb.instr_out[24:20]),
    // wsel bits, brought to WB stage
    .wsel(DUT.CPU.DP1.mewb.instr_out[11:7]),
    // 32-bit instruction, brought to WB stage
    .instr(DUT.CPU.DP1.mewb.instr_out),
    // PC for this instruction, brought to WB stage
    .pc(DUT.CPU.DP1.mewb.pc_out),
    // next PC to go to after this instruction, brought to WB stage
    .next_pc(DUT.CPU.DP1.mewb.next_pc_out),
    // target PC for this instruction. Branches and JAL: PC + imm32; JALR: R[rs] + imm32, brought to WB stage
    .branch_jump_target_pc(DUT.CPU.DP1.mewb.target_raw_out),
    // 32-bit decoded immediate, brought to WB stage
    .imm32(DUT.CPU.DP1.mewb.imm_out),
    // upper 20 bits as used by U-Type instructions (LUI, AUIPC), brought to WB stage. Can be the upper 20 bits of your decoded imm32 if your pipeline does this already.
    .utype_upper20(DUT.CPU.DP1.mewb.imm_out[31:12]),
    // 32-bit wdat to register file
    .reg_file_wdat(DUT.CPU.DP1.rfif.wdat),
    // 32-bit data memory address, brought to WB stage
    .data_mem_addr(DUT.CPU.DP1.mewb.dmemaddr_out),
    // 32-bit data memory store value, brought to WB stage
    .data_mem_store(DUT.CPU.DP1.mewb.dmemstore_out)
  );
  */
`endif

endmodule

program test(input logic CLK, output logic nRST, system_if.tb syif, output logic [13:0] dbg_addr_tb, input logic [31:0] dbg_data_out_tb);
  // import word type
  import cpu_types_pkg::word_t;

  // number of cycles
  int unsigned cycles = 0;

  initial
  begin
    nRST = 0;
    syif.tbCTRL = 0;
    syif.addr = 0;
    syif.store = 0;
    syif.WEN = 0;
    syif.REN = 0;
    @(posedge CLK);
    $display("Starting Processor.");
    nRST = 1;
    // wait for halt
    while (!syif.halt)
    begin
      @(posedge CLK);
      cycles++;
    end
    $display("Halted at %g time and ran for %d cycles.",$time, (cycles-1)/2);

    // Check if the halt signal is latched properly
    repeat (20) @(posedge CLK);
    if (!syif.halt) begin
      $display("WARNING! Halt signal is not maintained after processor halts!");
    end

    nRST = 0;
    dump_memory();
    $finish;
  end

`ifdef USE_VIVADO
  task automatic dump_memory();
    string filename = "memcpu.mem";
    int memfd = $fopen(filename,"w");
    if (memfd)
      $display("Starting memory dump via debug port.");
    else
      begin $display("Failed to open %s.",filename); $finish; end
    for (int unsigned i = 0; i < 16384; i++) begin
      dbg_addr_tb = i;
      repeat (2) @(posedge CLK);
      if ((dbg_data_out_tb | ~dbg_data_out_tb) !== 32'hffffffff) begin
        $fdisplay(memfd, "%h", 32'h00000000);
      end else begin
        $fdisplay(memfd, "%h", dbg_data_out_tb);
      end
    end

    $fclose(memfd);
    dbg_addr_tb = 0;
    $display("Finished memory dump via debug port.");
  endtask
`else
  task automatic dump_memory();
    string filename = "memcpu.hex";
    int memfd;

    syif.tbCTRL = 1;
    syif.addr = 0;
    syif.WEN = 0;
    syif.REN = 0;

    memfd = $fopen(filename,"w");
    if (memfd)
      $display("Starting memory dump.");
    else
      begin $display("Failed to open %s.",filename); $finish; end

    for (int unsigned i = 0; memfd && i < 16384; i++)
    begin
      int chksum = 0;
      bit [7:0][7:0] values;
      string ihex;

      syif.addr = i << 2;
      syif.REN = 1;
      repeat (4) @(posedge CLK);
      if (syif.load === 0)
        continue;
      values = {8'h04,16'(i),8'h00,syif.load};
      foreach (values[j])
        chksum += values[j];
      chksum = 16'h100 - chksum;
      ihex = $sformatf(":04%h00%h%h",16'(i),syif.load,8'(chksum));
      $fdisplay(memfd,"%s",ihex.toupper());
    end //for
    if (memfd)
    begin
      syif.tbCTRL = 0;
      syif.REN = 0;
      $fdisplay(memfd,":00000001FF");
      $fclose(memfd);
      $display("Finished memory dump.");
    end
  endtask
`endif
endprogram
