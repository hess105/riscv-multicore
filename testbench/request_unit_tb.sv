`include "request_unit_if.vh"

`timescale 1ns / 1ns

module request_unit_tb;

    parameter PERIOD = 10;

    logic CLK = 0, nRST;

    always #(PERIOD/2) CLK++;

    // Interface
    request_unit_if ruif ();

    // test program

    // COMMENDED OUT TMP
    //test PROG (CLK, nRST, ruif);

`ifndef MAPPED
    request_unit DUT(CLK, nRST, ruif);
`else
    request_unit DUT(
    .\ruif.dWEN (ruif.dWEN),
    .\ruif.dREN (ruif.dREN),
    .\ruif.dhit (ruif.dhit),
    .\ruif.ihit (ruif.ihit),
    .\ruif.MemToReg (ruif.MemToReg),
    .\ruif.MemWrite (ruif.MemWrite),
    .\ruif.ramREN (ruif.ramREN),
    .\ruif.ramWEN (ruif.ramWEN),
    .\nrst (nRST),
    .\clk (CLK)
    );
`endif

// RESET_DUT()

task reset_dut();
begin
    nRST = 1'b0;
    @(negedge CLK);
    nRST = 1'b1;
    @(posedge CLK);
end
endtask

// ASSIGN_STUFF()

integer TEST_ID;

task assign_stuff(
    input logic ihit, dhit, MemToReg, MemWrite,
    input integer delay, testID
);
begin

    TEST_ID = testID;

    ruif.MemToReg = MemToReg;
    ruif.MemWrite = MemWrite;

    @(negedge CLK);

    ruif.ihit = ihit;
    ruif.dhit = dhit;


    repeat(delay) @(posedge CLK);

end

endtask

initial begin

    // Notes:

    // INPUTS
        // ihit, dhit, MemToReg, MemWrite
    
    // OUTPUTS
        // dWEN, dREN

    // Initialize
    ruif.dhit = 1'b0;
    ruif.ihit = 1'b0;
    ruif.MemToReg = 1'b0;
    ruif.MemWrite = 1'b0;

    @(posedge CLK);

    reset_dut();

    // assign_stuff (
    //    ihit,
    //    dhit,
    //    MemToReg,
    //    MemWrite,
    //    delay
    //    testID

    // Simulated reading of instruction
    

    $finish;

end

endmodule