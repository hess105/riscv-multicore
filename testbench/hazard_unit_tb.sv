`timescale 1 ns / 1 ns
`include "hazard_unit_if.vh"
`include "cpu_types_pkg.vh"

module hazard_unit_tb;

  import cpu_types_pkg::*;

  parameter PERIOD = 10;
  integer TEST_ID;

  // clock/reset
  logic CLK = 1'b0;
  logic nRST = 1'b0;

  // simple clock
  always #(PERIOD/2) CLK = ~CLK;

  // interface
  hazard_unit_if huif();

  // DUT
  `ifndef MAPPED
    hazard_unit DUT (huif);
  `endif

  initial begin

    // Initialize
    TEST_ID = 0;
    huif.rd = '0;
    huif.instr = '0;
    huif.MemRead = 1'b0;

    huif.Jump = '0;
    huif.Jalr = '0;
    huif.Branch = '0;
    huif.branch_taken = '0;

    // Reset
    nRST = 0;
    @(negedge CLK);
    nRST = 1;
    @(posedge CLK);

    // Test 1: No Hazard
    // Writes to rd=5. Reads from rs1=5
    // Handled by forwarding, hazard unit does nothing
    TEST_ID = 1;
    $display("Test %0d: No Hazard (ALU op, matching registers)", TEST_ID);
    huif.rd = 5'd5;
    huif.instr = 32'h00028313; // addi t1, t0, 0 (t0=x5, so rs1=5)
    huif.MemRead = 1'b0; // not a load
    @(posedge CLK);
    assert (huif.NOP == 1'b0 && huif.PCWrite == 1'b1 && huif.ifidWEN == 1'b1) else $fatal("Test %0d Failed", TEST_ID);

    // Test 2: Load-Use Hazard detected (rs1)
    // lw in EX writes to rd=5, nstruction in ID reads from rs1=5
    TEST_ID = 2;
    $display("Test %0d: Load-Use Hazard on rs1", TEST_ID);
    huif.rd = 5'd5;
    huif.instr = 32'h00028313; // addi t1, t0, 0 (t0=x5, so rs1=5)
    huif.MemRead = 1'b1; // load
    @(posedge CLK);
    assert (huif.NOP == 1'b1 && huif.PCWrite == 1'b0 && huif.ifidWEN == 1'b0) else $fatal("Test %0d Failed", TEST_ID);

    // Test 3: No Hazard (Load to different register) 
    // lw in EX writes to rd=10, instruction in ID reads from rs1=5 and rs2=6
    TEST_ID = 3;
    $display("Test %0d: No Hazard (Load to different register)", TEST_ID);
    huif.rd = 5'd10; // rd is x10
    huif.instr = 32'h006283b3; // add t2, t0, t1 (reads from x5 and x6)
    huif.MemRead = 1'b1; // load
    @(posedge CLK);
    assert (huif.NOP == 1'b0 && huif.PCWrite == 1'b1 && huif.ifidWEN == 1'b1) else $fatal("Test %0d Failed", TEST_ID);

    // Test 4: Load-Use Hazard detected (rs2)
    // lw in EX writes to rd=6, instruction in ID reads from rs2=6
    TEST_ID = 4;
    $display("Test %0d: Load-Use Hazard on rs2", TEST_ID);
    huif.rd = 5'd6;
    huif.instr = 32'h006283b3; // add t2, t0, t1 (t1=x6, so rs2=6)
    huif.MemRead = 1'b1; // load
    @(posedge CLK);
    assert (huif.NOP == 1'b1 && huif.PCWrite == 1'b0 && huif.ifidWEN == 1'b0) else $fatal("Test %0d Failed", TEST_ID);

    // Test 5: No Hazard (Load writes to x0)
    // lw in EX writes to rd=0, instruction in ID reads from rs1=0
    TEST_ID = 5;
    $display("Test %0d: No Hazard (Load to x0)", TEST_ID);
    huif.rd = 5'd0; // rd is x0
    huif.instr = 32'h00000313; // addi t1, zero, 0 (reads from x0)
    huif.MemRead = 1'b1; // load
    @(posedge CLK);
    assert (huif.NOP == 1'b0 && huif.PCWrite == 1'b1 && huif.ifidWEN == 1'b1) else $fatal("Test %0d Failed", TEST_ID);

    // JUMPING STUFF

    // NORMAL
    TEST_ID = 6;
    $display("Test %0d: Normal Operation", TEST_ID);
    huif.Jump = 1'b0;
    huif.Jalr = 1'b0;
    huif.Branch = 1'b0;
    huif.branch_taken = 1'b0; 
    @(posedge CLK);
    assert (huif.jumping == 1'b0 && huif.next_pc_mux == 2'b00) else $fatal("Test %0d Failed", TEST_ID);

    // BR
    TEST_ID = 7;
    $display("Test %0d: Take Branch", TEST_ID);
    huif.Jump = 1'b0;
    huif.Jalr = 1'b0;
    huif.Branch = 1'b1;
    huif.branch_taken = 1'b1; 
    @(posedge CLK);
    assert (huif.jumping == 1'b1 && huif.next_pc_mux == 2'b01) else $fatal("Test %0d Failed", TEST_ID);

    // JAL
    TEST_ID = 8;
    $display("Test %0d: Take JAL", TEST_ID);
    huif.Jump = 1'b1;
    huif.Jalr = 1'b0;
    huif.Branch = 1'b0;
    huif.branch_taken = 1'b0; 
    @(posedge CLK);
    assert (huif.jumping == 1'b1 && huif.next_pc_mux == 2'b10) else $fatal("Test %0d Failed", TEST_ID);

    // JALR
    TEST_ID = 9;
    $display("Test %0d: Take JALR", TEST_ID);
    huif.Jump = 1'b1;
    huif.Jalr = 1'b1;
    huif.Branch = 1'b0;
    huif.branch_taken = 1'b0; 
    @(posedge CLK);
    assert (huif.jumping == 1'b1 && huif.next_pc_mux == 2'b11) else $fatal("Test %0d Failed", TEST_ID);


    $finish;
  end

endmodule