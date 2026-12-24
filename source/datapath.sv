/*
  Eric Villasenor
  evillase@gmail.com

  Five stage pipeline: IF -> ID -> EX -> MEM -> WB

  Hazards
    - data:      EX results are forwarded from MEM and WB
    - load-use:  a load (or lr/sc) followed by a user of rd stalls one cycle
    - control:   predict not-taken; branches and jumps redirect from MEM
    - data miss: the whole pipeline holds until dhit
    - instruction miss: IF sends bubbles while the rest keeps running
*/

`include "datapath_cache_if.vh"
`include "control_unit_if.vh"
`include "register_file_if.vh"
`include "alu_file_if.vh"
`include "immediate_generator_if.vh"
`include "forward_unit_if.vh"
`include "cpu_types_pkg.vh"

module datapath (
  input logic CLK, nRST,
  datapath_cache_if.dp dpif
);
  import cpu_types_pkg::*;

  parameter word_t PC_INIT = '0;

  // ------------------------------------------------------------
  // Pipeline registers. All zeros is a bubble.
  // ------------------------------------------------------------
  typedef struct packed {
    word_t pc;
    word_t instr;
  } if_id_t;

  typedef struct packed {
    logic       halt;
    logic       reg_write;
    logic       mem_to_reg;  // rd comes from the data cache (load, lr, sc)
    logic       mem_read;
    logic       mem_write;
    logic       atomic;
    logic       pc_to_reg;   // rd = pc + 4 (jal, jalr)
    logic       jump;
    logic       jalr;
    logic       branch;
    logic [3:0] alu_op;
    logic [3:0] branch_op;
    logic [1:0] src_a;
    logic       src_b;
    regbits_t   rs1, rs2, rd;
    word_t      pc, rdat1, rdat2, imm;
  } id_ex_t;

  typedef struct packed {
    logic     halt;
    logic     reg_write;
    logic     mem_to_reg;
    logic     mem_read;
    logic     mem_write;
    logic     atomic;
    logic     redirect;     // taken branch or jump
    regbits_t rd;
    word_t    result;       // ALU result (memory address) or pc + 4
    word_t    store_data;
    word_t    target;
  } ex_mem_t;

  typedef struct packed {
    logic     reg_write;
    regbits_t rd;
    word_t    wdata;
  } mem_wb_t;

  if_id_t  if_id;
  id_ex_t  id_ex, id_next;
  ex_mem_t ex_mem, ex_next;
  mem_wb_t mem_wb, mem_next;

  control_unit_if  cuif ();
  register_file_if rfif ();
  alu_file_if      auif ();
  immgen_if        igif ();
  forward_unit_if  fuif ();

  control_unit        cu  (cuif);
  register_file       rf  (CLK, nRST, rfif);
  alu_file            af  (auif);
  immediate_generator ig  (igif);
  forward_unit        fwd (fuif);

  // ------------------------------------------------------------
  // Stall and flush control
  // ------------------------------------------------------------
  word_t pc, redirect_pc;
  logic  mem_stall, load_use, advance, flush, redirect_pending, pc_en;

  assign mem_stall = (ex_mem.mem_read || ex_mem.mem_write) && !dpif.dhit;
  assign advance   = !mem_stall && !ex_mem.halt;  // a halt in MEM freezes the core
  assign load_use  = id_ex.mem_to_reg && (id_ex.rd != '0)
                     && (id_ex.rd == if_id.instr[19:15] || id_ex.rd == if_id.instr[24:20]);

  // A redirect that arrives during an instruction miss is held until the PC can move.
  assign flush = ex_mem.redirect || redirect_pending;
  assign pc_en = dpif.ihit && advance && (flush || !load_use);

  always_ff @(posedge CLK, negedge nRST) begin
    if (!nRST) begin
      pc               <= PC_INIT;
      redirect_pc      <= '0;
      redirect_pending <= 1'b0;
    end else begin
      if (ex_mem.redirect) redirect_pc <= ex_mem.target;
      redirect_pending <= flush && !pc_en;
      if (pc_en) begin
        pc <= ex_mem.redirect  ? ex_mem.target :
              redirect_pending ? redirect_pc :
              pc + 32'd4;
      end
    end
  end

  // ------------------------------------------------------------
  // ID
  // ------------------------------------------------------------
  assign cuif.instr = if_id.instr;
  assign igif.instr = if_id.instr;
  assign rfif.rsel1 = if_id.instr[19:15];
  assign rfif.rsel2 = if_id.instr[24:20];

  always_comb begin
    id_next.halt       = cuif.halt;
    id_next.reg_write  = cuif.RegWrite;
    id_next.mem_to_reg = cuif.MemToReg;
    id_next.mem_read   = cuif.MemRead;
    id_next.mem_write  = cuif.MemWrite;
    id_next.atomic     = cuif.datomic;
    id_next.pc_to_reg  = cuif.PcToReg;
    id_next.jump       = cuif.Jump;
    id_next.jalr       = cuif.Jalr;
    id_next.branch     = cuif.Branch;
    id_next.alu_op     = cuif.ALUOp;
    id_next.branch_op  = cuif.FlagSel;
    id_next.src_a      = cuif.ALUSrcA;
    id_next.src_b      = cuif.ALUSrcB;
    id_next.rs1        = if_id.instr[19:15];
    id_next.rs2        = if_id.instr[24:20];
    id_next.rd         = if_id.instr[11:7];
    id_next.pc         = if_id.pc;
    id_next.rdat1      = rfif.rdat1;
    id_next.rdat2      = rfif.rdat2;
    id_next.imm        = igif.immediate;
  end

  // ------------------------------------------------------------
  // EX
  // ------------------------------------------------------------
  word_t op1, op2;  // register operands after forwarding
  logic  condition, taken;

  assign fuif.rs1_ex       = id_ex.rs1;
  assign fuif.rs2_ex       = id_ex.rs2;
  assign fuif.rd_mem       = ex_mem.rd;
  assign fuif.rd_wb        = mem_wb.rd;
  assign fuif.RegWrite_mem = ex_mem.reg_write;
  assign fuif.RegWrite_wb  = mem_wb.reg_write;

  always_comb begin
    case (fuif.ForwardA)
      2'b01:   op1 = ex_mem.result;
      2'b10:   op1 = mem_wb.wdata;
      default: op1 = id_ex.rdat1;
    endcase
    case (fuif.ForwardB)
      2'b01:   op2 = ex_mem.result;
      2'b10:   op2 = mem_wb.wdata;
      default: op2 = id_ex.rdat2;
    endcase

    case (id_ex.src_a)
      2'b00:   auif.a = op1;
      2'b01:   auif.a = id_ex.imm;
      2'b10:   auif.a = id_ex.pc;
      default: auif.a = '0;
    endcase
    auif.b     = id_ex.src_b ? id_ex.imm : op2;
    auif.aluop = id_ex.alu_op;

    // branch_op[2:1] picks the comparison, branch_op[0] inverts it
    case (id_ex.branch_op[2:1])
      2'b00:   condition = (op1 == op2);
      2'b01:   condition = ($signed(op1) < $signed(op2));
      default: condition = (op1 < op2);
    endcase
    taken = id_ex.branch && (condition ^ id_ex.branch_op[0]);

    ex_next.halt       = id_ex.halt;
    ex_next.reg_write  = id_ex.reg_write;
    ex_next.mem_to_reg = id_ex.mem_to_reg;
    ex_next.mem_read   = id_ex.mem_read;
    ex_next.mem_write  = id_ex.mem_write;
    ex_next.atomic     = id_ex.atomic;
    ex_next.redirect   = id_ex.jump || taken;
    ex_next.rd         = id_ex.rd;
    ex_next.result     = id_ex.pc_to_reg ? id_ex.pc + 32'd4 : auif.out;
    ex_next.store_data = op2;
    // jalr target is rs1 + imm (the ALU result) with bit 0 cleared
    ex_next.target     = id_ex.jalr ? {auif.out[31:1], 1'b0} : id_ex.pc + id_ex.imm;
  end

  // ------------------------------------------------------------
  // MEM
  // ------------------------------------------------------------
  assign dpif.dmemREN   = ex_mem.mem_read;
  assign dpif.dmemWEN   = ex_mem.mem_write;
  assign dpif.dmemaddr  = ex_mem.result;
  assign dpif.dmemstore = ex_mem.store_data;
  assign dpif.datomic   = ex_mem.atomic;

  assign mem_next.reg_write = ex_mem.reg_write;
  assign mem_next.rd        = ex_mem.rd;
  assign mem_next.wdata     = ex_mem.mem_to_reg ? dpif.dmemload : ex_mem.result;

  // ------------------------------------------------------------
  // WB (register file writes on the falling edge)
  // ------------------------------------------------------------
  assign rfif.WEN  = mem_wb.reg_write;
  assign rfif.wsel = mem_wb.rd;
  assign rfif.wdat = mem_wb.wdata;

  // ------------------------------------------------------------
  // IF and pipeline registers
  // ------------------------------------------------------------
  assign dpif.imemaddr = pc;
  assign dpif.imemREN  = !(dpif.halt || ex_mem.halt);

  always_ff @(posedge CLK, negedge nRST) begin
    if (!nRST) begin
      if_id     <= '0;
      id_ex     <= '0;
      ex_mem    <= '0;
      mem_wb    <= '0;
      dpif.halt <= 1'b0;
    end else begin
      // registered so the data cache starts flushing after the last store is done
      dpif.halt <= ex_mem.halt;

      if (advance) begin
        mem_wb <= mem_next;
        ex_mem <= flush ? '0 : ex_next;
        id_ex  <= (flush || load_use) ? '0 : id_next;
        if (flush)          if_id <= '0;
        else if (!load_use) if_id <= dpif.ihit ? {pc, dpif.imemload} : '0;
      end
    end
  end

endmodule
