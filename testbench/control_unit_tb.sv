`timescale 1 ns / 1 ns
`include "control_unit_if.vh"

typedef enum logic [7:0] {
    INSTR_ADD,
    INSTR_SUB,
    INSTR_XOR,
    INSTR_OR,
    INSTR_AND,
    INSTR_SLL,
    INSTR_SRL,
    INSTR_SRA,
    INSTR_SLT,
    INSTR_SLTU,

    INSTR_ADDI,
    INSTR_XORI,
    INSTR_ORI,
    INSTR_ANDI,
    INSTR_SLLI,
    INSTR_SRLI,
    INSTR_SRAI,
    INSTR_SLTI,
    INSTR_SLTIU,
    INSTR_LW,
    INSTR_JALR,

    INSTR_SW,

    INSTR_BEQ,
    INSTR_BNE,
    INSTR_BLT,
    INSTR_BLTU,
    INSTR_BGE,
    INSTR_BGEU,

    INSTR_JAL,

    INSTR_LUI,
    INSTR_AUIPC,

    INSTR_HALT
} instr_name_t;

module control_unit_tb;

    parameter PERIOD = 10;

    logic CLK = 0, nRST;

    // clock
    always #(PERIOD/2) CLK = ~CLK;

    instr_name_t current_instr;

    // interface
    control_unit_if cuif ();

`ifndef MAPPED
    control_unit DUT(cuif);
`else
    // none cuz we mapped I hope
`endif

task reset_dut();
begin
    nRST = 1'b0;
    @(posedge CLK);
    nRST = 1'b1;
    @(posedge CLK);
end
endtask

task send_instr(input logic [31:0] instr);
begin
    cuif.instr = instr;
    @(posedge CLK);
end
endtask

initial begin
    // R-Type
    current_instr = INSTR_ADD;
    send_instr({7'b0000000, 5'b00111, 5'b00110, 3'b000, 5'b00101, 7'b0110011}); // ADD

    current_instr = INSTR_SUB;
    send_instr({7'b0100000, 5'b00111, 5'b00110, 3'b000, 5'b00101, 7'b0110011}); // SUB

    current_instr = INSTR_XOR;
    send_instr({7'b0000000, 5'b00111, 5'b00110, 3'b100, 5'b00101, 7'b0110011}); // XOR

    current_instr = INSTR_OR;
    send_instr({7'b0000000, 5'b00111, 5'b00110, 3'b110, 5'b00101, 7'b0110011}); // OR

    current_instr = INSTR_AND;
    send_instr({7'b0000000, 5'b00111, 5'b00110, 3'b111, 5'b00101, 7'b0110011}); // AND

    current_instr = INSTR_SLL;
    send_instr({7'b0000000, 5'b00111, 5'b00110, 3'b001, 5'b00101, 7'b0110011}); // SLL

    current_instr = INSTR_SRL;
    send_instr({7'b0000000, 5'b00111, 5'b00110, 3'b101, 5'b00101, 7'b0110011}); // SRL

    current_instr = INSTR_SRA;
    send_instr({7'b0100000, 5'b00111, 5'b00110, 3'b101, 5'b00101, 7'b0110011}); // SRA

    current_instr = INSTR_SLT;
    send_instr({7'b0000000, 5'b00111, 5'b00110, 3'b010, 5'b00101, 7'b0110011}); // SLT

    current_instr = INSTR_SLTU;
    send_instr({7'b0000000, 5'b00111, 5'b00110, 3'b011, 5'b00101, 7'b0110011}); // SLTU

    // I-Type
    current_instr = INSTR_ADDI;
    send_instr({12'b000000001111, 5'b00110, 3'b000, 5'b00101, 7'b0010011}); // ADDI

    current_instr = INSTR_XORI;
    send_instr({12'b000000001111, 5'b00110, 3'b100, 5'b00101, 7'b0010011}); // XORI

    current_instr = INSTR_ORI;
    send_instr({12'b000000001111, 5'b00110, 3'b110, 5'b00101, 7'b0010011}); // ORI

    current_instr = INSTR_ANDI;
    send_instr({12'b000000001111, 5'b00110, 3'b111, 5'b00101, 7'b0010011}); // ANDI

    current_instr = INSTR_SLLI;
    send_instr({12'b0000000_01010, 5'b00110, 3'b001, 5'b00101, 7'b0010011}); // SLLI (imm[11:0]=0000000|shamt=01010)

    current_instr = INSTR_SRLI;
    send_instr({12'b0000000_01010, 5'b00110, 3'b101, 5'b00101, 7'b0010011}); // SRLI (funct7=0000000)

    current_instr = INSTR_SRAI;
    send_instr({12'b0100000_01010, 5'b00110, 3'b101, 5'b00101, 7'b0010011}); // SRAI (funct7=0100000)

    current_instr = INSTR_SLTI;
    send_instr({12'b000000001111, 5'b00110, 3'b010, 5'b00101, 7'b0010011}); // SLTI

    current_instr = INSTR_SLTIU;
    send_instr({12'b000000001111, 5'b00110, 3'b011, 5'b00101, 7'b0010011}); // SLTIU

    current_instr = INSTR_LW;
    send_instr({12'b000000000100, 5'b00110, 3'b010, 5'b00101, 7'b0000011}); // LW

    current_instr = INSTR_JALR;
    send_instr({12'b000000001000, 5'b00110, 3'b000, 5'b00101, 7'b1100111}); // JALR

    // S-Type
    current_instr = INSTR_SW;
    send_instr({7'b0000000, 5'b00111, 5'b00110, 3'b010, 5'b00100, 7'b0100011}); // SW

    // B-Type (+16 imm)  imm layout: [12|10:5|rs2|rs1|funct3|4:1|11|opcode]
    current_instr = INSTR_BEQ;
    send_instr({1'b0, 6'b000000, 5'b00111, 5'b00110, 3'b000, 4'b1000, 1'b0, 7'b1100011}); // BEQ

    current_instr = INSTR_BNE;
    send_instr({1'b0, 6'b000000, 5'b00111, 5'b00110, 3'b001, 4'b1000, 1'b0, 7'b1100011}); // BNE

    current_instr = INSTR_BLT;
    send_instr({1'b0, 6'b000000, 5'b00111, 5'b00110, 3'b100, 4'b1000, 1'b0, 7'b1100011}); // BLT

    current_instr = INSTR_BLTU;
    send_instr({1'b0, 6'b000000, 5'b00111, 5'b00110, 3'b110, 4'b1000, 1'b0, 7'b1100011}); // BLTU

    current_instr = INSTR_BGE;
    send_instr({1'b0, 6'b000000, 5'b00111, 5'b00110, 3'b101, 4'b1000, 1'b0, 7'b1100011}); // BGE

    current_instr = INSTR_BGEU;
    send_instr({1'b0, 6'b000000, 5'b00111, 5'b00110, 3'b111, 4'b1000, 1'b0, 7'b1100011}); // BGEU

    // J-Type (JAL)  imm layout: [20|10:1|11|19:12|rd|opcode]
    current_instr = INSTR_JAL;
    send_instr({1'b0, 10'b0000000100, 1'b0, 8'b00000000, 5'b00101, 7'b1101111}); // JAL

    // U-Type
    current_instr = INSTR_LUI;
    send_instr({20'b00000000000000010000, 5'b00101, 7'b0110111}); // LUI

    current_instr = INSTR_AUIPC;
    send_instr({20'b00000000000000010000, 5'b00101, 7'b0010111}); // AUIPC

    // Other
    current_instr = INSTR_HALT;
    send_instr({7'b0000000, 5'b00000, 5'b00000, 3'b000, 5'b00000, 7'b1111111}); // HALT (custom)

    @(posedge CLK);
    $display("Finished...");
    $finish;
end

endmodule
