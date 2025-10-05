`include "forward_unit_if.vh"
`include "cpu_types_pkg.vh"

module hazard_unit (
    hazard_unit_if.huif huif
);
import cpu_types_pkg::*;

always_comb begin

    // Traditional Hazard Logic

    huif.NOP = 1'b0;
    huif.PCWrite = 1'b1;
    huif.ifidWEN = 1'b1;

    // stall only if EX is a load AND ID uses its result
    if (huif.MemRead && (huif.rd != 5'd0) && ((huif.rd == huif.instr[19:15]) || (huif.rd == huif.instr[24:20]))) begin
        huif.NOP = 1'b1;
        huif.PCWrite = 1'b0;
        huif.ifidWEN = 1'b0;
    end

    // Jump and Flush Logic
      // We know if any of these occur, we need to flush IFID IDEX and huif

    if (huif.branch_taken && huif.Branch) begin
      //pcif.next_pc = huif.br_target_out;
      huif.next_pc_mux = 2'b01;
      huif.jumping = 1'b1;
    end else if (huif.Jalr && huif.Jump) begin
      //pcif.next_pc = huif.jalr_target_out;
      huif.next_pc_mux = 2'b11;
      huif.jumping = 1'b1;
    end else if (huif.Jump) begin 
      //pcif.next_pc = huif.jal_target_out;
      huif.next_pc_mux = 2'b10;
      huif.jumping = 1'b1;
    end else begin
      //pcif.next_pc = pcif.pc + 32'd4;
      huif.next_pc_mux = 2'b00;
      huif.jumping = 1'b0;
    end
end


endmodule