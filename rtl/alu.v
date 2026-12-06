// 16-bit ALU. op codes match the R-type funct field:
//   000 ADD, 001 SUB, 010 AND, 011 OR, 100 XOR, 101 SLT (signed), 110 SLL, 111 SRL
module alu (
    input      [15:0] a,
    input      [15:0] b,
    input      [2:0]  op,
    output reg [15:0] y
);
    always @* begin
        case (op)
            3'b000:  y = a + b;
            3'b001:  y = a - b;
            3'b010:  y = a & b;
            3'b011:  y = a | b;
            3'b100:  y = a ^ b;
            3'b101:  y = ($signed(a) < $signed(b)) ? 16'd1 : 16'd0;
            3'b110:  y = a << b[3:0];
            3'b111:  y = a >> b[3:0];
            default: y = 16'h0000;
        endcase
    end
endmodule
