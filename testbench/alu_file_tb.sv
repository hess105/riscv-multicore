`include "alu_file_if.vh"
`timescale 1 ns / 1 ns

typedef enum logic [3:0] {
    SLL = 4'b0000,
    SRL = 4'b0001,
    SRA = 4'b0010,
    ADD = 4'b0011,
    SUB = 4'b0100,
    AND = 4'b0101,
    OR = 4'b0110,
    XOR = 4'b0111,
    SLT = 4'b1010,
    SLTU = 4'b1011
} aluop_codes;

module alu_file_tb;

    parameter PERIOD = 10;

    logic CLK = 0, nRST;
    int TEST_COUNT;

    // clock
    always #(PERIOD/2) CLK++;

    //interface
    alu_file_if afif ();

    //test program
    test PROG (CLK, nRST, afif);

`ifndef MAPPED
    alu_file DUT(CLK, nRST, afif);
`else
    alu_file DUT(
        .\afif.is_zero (afif.is_zero),
        .\afif.is_neg (afif.is_neg),
        .\afif.is_overflow (afif.is_overflow),
        .\afif.aluop (afif.aluop),
        .\afif.a (afif.a),
        .\afif.b (afif.b),
        .\afif.out (afif.out),
        .\nRST (nRST),
        .\CLK (CLK)
    );
`endif

// Tasks

// execute with variable opcode
task send_instruction(
    input int test_count,
    input logic [31:0] reg_a,
    input logic [31:0] reg_b,
    input aluop_codes aluop,
    input logic [31:0] expected_out,
    input logic expected_is_zero,
    input logic expected_is_overflow,
    input logic expected_is_neg
);
begin
    @(negedge CLK);

    TEST_COUNT = test_count;

    afif.a = reg_a;
    afif.b = reg_b;
    afif.aluop = aluop;

    #(1ns);

    if (afif.out != expected_out) begin
        $display("OUT FAIL: Test %d, got %d , expected %d", test_count, afif.out, expected_out);
    end 

    if (afif.is_zero != expected_is_zero) begin
        $display("ZERO FAIL: Test %d, got %d, expected %d", test_count, afif.is_zero, expected_is_zero);
    end

    if (afif.is_overflow != expected_is_overflow) begin
        $display("OVERFLOW FAIL: Test %d, got %d, expected %d", test_count, afif.is_overflow, expected_is_overflow);
    end

    if (afif.is_neg != expected_is_neg) begin
        $display("NEGATIVE FAIL: Test %d, got %d, expected %d", test_count, afif.is_neg, expected_is_neg);
    end

    if ({afif.out, afif.is_zero, afif.is_overflow, afif.is_neg} == {expected_out, expected_is_zero, expected_is_overflow, expected_is_neg}) begin
        $display("TEST %d PASSED", test_count);
    end

    
end
endtask

endmodule

program test(
    input logic CLK,
    alu_file_if.tb afif
);

initial begin

    // ADD
    send_instruction( 1, 32'h0000_0001, 32'h0000_0001, ADD,  32'h0000_0002, 1'b0, 1'b0, 1'b0); // 1+1=2
    send_instruction( 2, 32'h7FFF_FFFF, 32'h0000_0001, ADD,  32'h8000_0000, 1'b0, 1'b1, 1'b1); // +max + 1 -> overflow
    send_instruction( 3, 32'hFFFF_FFFF, 32'h0000_0001, ADD,  32'h0000_0000, 1'b1, 1'b0, 1'b0); // -1 + 1 = 0
    send_instruction( 4, 32'h8000_0000, 32'hFFFF_FFFF, ADD,  32'h7FFF_FFFF, 1'b0, 1'b1, 1'b0); // min + (-1) -> overflow

    // SUB
    send_instruction( 5, 32'h0000_0005, 32'h0000_0003, SUB,  32'h0000_0002, 1'b0, 1'b0, 1'b0); // 5-3=2
    send_instruction( 6, 32'h0000_0000, 32'h0000_0001, SUB,  32'hFFFF_FFFF, 1'b0, 1'b0, 1'b1); // 0-1=-1
    send_instruction( 7, 32'h8000_0000, 32'h0000_0001, SUB,  32'h7FFF_FFFF, 1'b0, 1'b1, 1'b0); // min - 1 -> overflow
    send_instruction( 8, 32'h7FFF_FFFF, 32'hFFFF_FFFF, SUB,  32'h8000_0000, 1'b0, 1'b1, 1'b1); // +max - (-1) -> overflow

    // AND
    send_instruction( 9, 32'hAAAA_AAAA, 32'h5555_5555, AND,  32'h0000_0000, 1'b1, 1'b0, 1'b0); // disjoint
    send_instruction(10, 32'hFFFF_0000, 32'h0000_FFFF, AND,  32'h0000_0000, 1'b1, 1'b0, 1'b0);
    send_instruction(11, 32'h8000_0001, 32'hFFFF_FFFF, AND,  32'h8000_0001, 1'b0, 1'b0, 1'b1);

    // OR
    send_instruction(12, 32'hAAAA_AAAA, 32'h5555_5555, OR,   32'hFFFF_FFFF, 1'b0, 1'b0, 1'b1);
    send_instruction(13, 32'h0000_0000, 32'h0000_0000, OR,   32'h0000_0000, 1'b1, 1'b0, 1'b0);

    // XOR 
    send_instruction(14, 32'hAAAA_AAAA, 32'h5555_5555, XOR,  32'hFFFF_FFFF, 1'b0, 1'b0, 1'b1);
    send_instruction(15, 32'hDEAD_BEEF, 32'hDEAD_BEEF, XOR,  32'h0000_0000, 1'b1, 1'b0, 1'b0);

    // SLL
    send_instruction(16, 32'h0000_0001, 32'h0000_0001, SLL,  32'h0000_0002, 1'b0, 1'b0, 1'b0); // 1<<1
    send_instruction(17, 32'h0000_0001, 32'h0000_001F, SLL,  32'h8000_0000, 1'b0, 1'b0, 1'b1); // 1<<31
    send_instruction(18, 32'h4000_0000, 32'h0000_0001, SLL,  32'h8000_0000, 1'b0, 1'b0, 1'b1);

    // SRL
    send_instruction(19, 32'h8000_0000, 32'h0000_0001, SRL,  32'h4000_0000, 1'b0, 1'b0, 1'b0);
    send_instruction(20, 32'h0000_0001, 32'h0000_0001, SRL,  32'h0000_0000, 1'b1, 1'b0, 1'b0);

    // SRA
    send_instruction(21, 32'h8000_0000, 32'h0000_0001, SRA,  32'hC000_0000, 1'b0, 1'b0, 1'b1);
    send_instruction(22, 32'hF000_0000, 32'h0000_0004, SRA,  32'hFF00_0000, 1'b0, 1'b0, 1'b1);

    // SLT
    send_instruction(23, 32'hFFFF_FFFF, 32'h0000_0001, SLT,  32'h0000_0001, 1'b0, 1'b0, 1'b0); // -1<1 -> 1
    send_instruction(24, 32'h0000_0001, 32'hFFFF_FFFF, SLT,  32'h0000_0000, 1'b1, 1'b0, 1'b0); // 1<-1 -> 0
    send_instruction(25, 32'h8000_0000, 32'h7FFF_FFFF, SLT,  32'h0000_0001, 1'b0, 1'b0, 1'b0); // min<max -> 1
    send_instruction(26, 32'h0000_0005, 32'h0000_0005, SLT,  32'h0000_0000, 1'b1, 1'b0, 1'b0); // equal -> 0

    // SLTU
    send_instruction(27, 32'hFFFF_FFFF, 32'h0000_0001, SLTU, 32'h0000_0000, 1'b1, 1'b0, 1'b0); // max>1 -> 0
    send_instruction(28, 32'h0000_0001, 32'hFFFF_FFFF, SLTU, 32'h0000_0001, 1'b0, 1'b0, 1'b0); // 1<max -> 1
    send_instruction(29, 32'h0000_0005, 32'h0000_0005, SLTU, 32'h0000_0000, 1'b1, 1'b0, 1'b0); // equal -> 0

end

endprogram