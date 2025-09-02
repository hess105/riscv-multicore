`timescale 1ns / 10ps
`include "alu_file_if.vh"

module alu_file(
    alu_file_if.af afif
);

always_comb begin

    // Main logic shit for calculting afif.out
    casez (afif.aluop)
        4'b0000: afif.out = afif.a << afif.b[4:0]; //SLL
        4'b0001: afif.out = afif.a >> afif.b[4:0]; //SRL
        4'b0010: afif.out = ($signed(afif.a) >>> afif.b[4:0]); //SRA
            // use of $signed() casting since >>> doesnt work without this shit
        4'b0011: afif.out = afif.a + afif.b; //ADD
        4'b0100: afif.out = afif.a - afif.b; //SUB
        4'b0101: afif.out = afif.a & afif.b; //AND
        4'b0110: afif.out = afif.a | afif.b; //OR
        4'b0111: afif.out = afif.a ^ afif.b; //XOR
        4'b1010: begin //SLT (signed)
            casez({afif.a[31], afif.b[31]})
                2'b01: afif.out = 31'd0;
                2'b10: afif.out = 32'd1;
                default: afif.out = (afif.a < afif.b) ? 32'd1 : 32'd0;
            endcase
            end
        4'b1011: afif.out = (afif.a < afif.b) ? 32'd1 : 32'd0; //SLTU (unsigned)
        default: afif.out = 32'd0;
    endcase
    
    // Overflow Flag Logic

    // Notes:
    // For ADD: If both numbers are same sign (a[31] == b[31]) but the 
    // result is not the same sign (a[31] != out[31]) shows an overflow

    // Positive number + postive number should always be a positive number unless overflow
    // Negative number + negative number should always be a negative number unless overflow

    // Positive number + negative number can never overflow

    // For SUB: If both numbers are dif sign (a[31] != b[31]) and the
    // result is not the same sign (a[31] != out[31]) show an overflow

    // See above...

    casez (afif.aluop)
        4'b0011: begin //ADD overflow logic
            if ((afif.a[31] == afif.b[31]) & (afif.a[31] != afif.out[31])) begin
                afif.is_overflow = 1'b1;
            end else begin
                afif.is_overflow = 1'b0;
            end
        end 
        4'b0100: begin //SUB underflow logic
            if ((afif.a[31] != afif.b[31]) & (afif.a[31] != afif.out[31])) begin
                afif.is_overflow = 1'b1;
            end else begin
                afif.is_overflow = 1'b0;
            end
        end
        default: afif.is_overflow = 1'b0;
    endcase

    // Zero Flag Logic
    if (afif.out == 32'd0) begin
        afif.is_zero = 1'b1;
    end else begin
        afif.is_zero = 1'b0;
    end

    // Negative Flag Logic
    afif.is_neg = afif.out[31]; // correct?

end

endmodule