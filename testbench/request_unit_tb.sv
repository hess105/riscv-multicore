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
    .\ruif.dmemREN (ruif.dmemREN),
    .\ruif.dmemWEN (ruif.dmemWEN),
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
    input logic ihit, dhit, dREN, dWEN,
    input integer delay, testID
);
begin

    TEST_ID = testID;

    ruif.dREN = dREN;
    ruif.dWEN = dWEN;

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
    ruif.dREN = 1'b0;
    ruif.dWEN = 1'b0;

    @(posedge CLK);

    reset_dut();

    // Simulated reading of instruction
    assign_stuff(1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1);
    assign_stuff(1'b0, 1'b0, 1'b0, 1'b1, 1'b1, 2);
    assign_stuff(1'b0, 1'b0, 1'b1, 1'b0, 1'b1, 3);
    assign_stuff(1'b0, 1'b0, 1'b1, 1'b1, 1'b1, 4);
    assign_stuff(1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 5);
    assign_stuff(1'b0, 1'b1, 1'b0, 1'b1, 1'b1, 6);
    assign_stuff(1'b0, 1'b1, 1'b1, 1'b0, 1'b1, 7);
    assign_stuff(1'b0, 1'b1, 1'b1, 1'b1, 1'b1, 8);

    assign_stuff(1'b1, 1'b0, 1'b0, 1'b0, 1'b1, 9);
    assign_stuff(1'b1, 1'b0, 1'b0, 1'b1, 1'b1, 10);
    assign_stuff(1'b1, 1'b0, 1'b1, 1'b0, 1'b1, 11);
    assign_stuff(1'b1, 1'b0, 1'b1, 1'b1, 1'b1, 12);
    assign_stuff(1'b1, 1'b1, 1'b0, 1'b0, 1'b1, 13);
    assign_stuff(1'b1, 1'b1, 1'b0, 1'b1, 1'b1, 14);
    assign_stuff(1'b1, 1'b1, 1'b1, 1'b0, 1'b1, 15);
    assign_stuff(1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 16);
    

    $finish;

end

endmodule