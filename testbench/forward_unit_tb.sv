`timescale 1 ns / 1 ns
`include "forward_unit_if.vh"
`include "cpu_types_pkg.vh"

typedef enum logic [1:0] { 
    NORM = 2'b00,
    F_ALU = 2'b01,
    F_MEM = 2'b10
} forward_status;

module forward_unit_tb;

    import cpu_types_pkg::*;

    parameter PERIOD = 10;
    integer TEST_ID;

    // clock/reset
    logic CLK = 1'b0;
    logic nRST = 1'b0;

    forward_status FA, FB;

    // simple clock
    always #(PERIOD/2) CLK = ~CLK;

    // interface
    forward_unit_if fuif();

    `ifndef MAPPED
        forward_unit DUT (fuif);
    `endif

    always_comb begin
        FA = forward_status'(fuif.ForwardA);
        FB = forward_status'(fuif.ForwardB);
    end

    initial begin

        // Initalize
        TEST_ID = 0;
        fuif.rs1_ex = '0;
        fuif.rs2_ex = '0;
        fuif.rd_mem = '0;
        fuif.rd_wb = '0;
        fuif.RegWrite_Mem = '0;
        fuif.RegWrite_wb = '0;

        // reset pulse
        nRST = 0;
        @(negedge CLK);
        nRST = 1;
        @(posedge CLK);

        // Test 1: No hazards
        TEST_ID = 1;
        fuif.rs1_ex = 5'd1;
        fuif.rs2_ex = 5'd2;
        fuif.rd_mem = 5'd3;
        fuif.rd_wb = 5'd4;
        fuif.RegWrite_Mem = 1'b0;
        fuif.RegWrite_wb = 1'b0;
        @(posedge CLK);

        // Test 2: EX/MEM hazard on rs1
        TEST_ID = 2;
        fuif.rs1_ex = 5'd10;
        fuif.rs2_ex = 5'd0;
        fuif.rd_mem = 5'd10;
        fuif.rd_wb = 5'd0;
        fuif.RegWrite_Mem = 1'b1;
        fuif.RegWrite_wb = 1'b0;
        @(posedge CLK);

        // Test 3: EX/MEM hazard on rs2
        TEST_ID = 3;
        fuif.rs1_ex = 5'd0;
        fuif.rs2_ex = 5'd10;
        fuif.rd_mem = 5'd10;
        fuif.rd_wb = 5'd0;
        fuif.RegWrite_Mem = 1'b1;
        fuif.RegWrite_wb = 1'b0;
        @(posedge CLK);

        // Test 4: EX/WB hazard on rs1
        TEST_ID = 4;
        fuif.rs1_ex = 5'd11;
        fuif.rs2_ex = 5'd5;
        fuif.rd_mem = 5'd0;
        fuif.rd_wb = 5'd11;
        fuif.RegWrite_Mem = 1'b0;
        fuif.RegWrite_wb = 1'b1;
        @(posedge CLK);

        // Test 5: EX/WB hazard on rs2
        TEST_ID = 5;
        fuif.rs1_ex = 5'd5;
        fuif.rs2_ex = 5'd12;
        fuif.rd_mem = 5'd0;
        fuif.rd_wb = 5'd12;
        fuif.RegWrite_Mem = 1'b0;
        fuif.RegWrite_wb = 1'b1;
        @(posedge CLK);

        // Test 6: Priority check (MEM vs WB, MEM wins)
        TEST_ID = 6;
        fuif.rs1_ex = 5'd7;
        fuif.rs2_ex = 5'd0;
        fuif.rd_mem = 5'd7;
        fuif.rd_wb = 5'd7;
        fuif.RegWrite_Mem = 1'b1;
        fuif.RegWrite_wb = 1'b1;
        @(posedge CLK);

        $finish;
    end
endmodule
