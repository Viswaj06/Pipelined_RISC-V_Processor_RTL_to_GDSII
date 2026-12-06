// Single-cycle control unit for the 16-bit RISC core
// opcode: 0000 R-type | 0001 ADDI | 0010 ANDI | 0011 ORI | 0100 LW | 0101 SW
//         0110 BEQ    | 0111 BNE  | 1000 J    | 1111 HALT
// alu_op uses the same 3-bit codes as the R-type funct field:
//   000 ADD, 001 SUB, 010 AND, 011 OR, 100 XOR, 101 SLT, 110 SLL, 111 SRL
module control_unit (
    input      [3:0] opcode,
    input      [2:0] funct,
    output reg       reg_write,
    output reg       alu_src,     // 1: ALU operand B = immediate, 0: register
    output reg       mem_write,
    output reg       mem_to_reg,  // 1: write-back data comes from data memory
    output reg       branch_eq,
    output reg       branch_ne,
    output reg       jump,
    output reg       halt,
    output reg       rt_is_src,   // 1: field [11:9] is a source (SW, BEQ, BNE)
    output reg [2:0] alu_op
);
    always @* begin
        // defaults: behave like a NOP
        reg_write  = 1'b0;
        alu_src    = 1'b0;
        mem_write  = 1'b0;
        mem_to_reg = 1'b0;
        branch_eq  = 1'b0;
        branch_ne  = 1'b0;
        jump       = 1'b0;
        halt       = 1'b0;
        rt_is_src  = 1'b0;
        alu_op     = 3'b000;

        case (opcode)
            4'b0000: begin reg_write = 1'b1; alu_op = funct; end              // R-type
            4'b0001: begin reg_write = 1'b1; alu_src = 1'b1; alu_op = 3'b000; end // ADDI
            4'b0010: begin reg_write = 1'b1; alu_src = 1'b1; alu_op = 3'b010; end // ANDI
            4'b0011: begin reg_write = 1'b1; alu_src = 1'b1; alu_op = 3'b011; end // ORI
            4'b0100: begin reg_write = 1'b1; alu_src = 1'b1; mem_to_reg = 1'b1;
                           alu_op = 3'b000; end                                // LW
            4'b0101: begin mem_write = 1'b1; alu_src = 1'b1; rt_is_src = 1'b1;
                           alu_op = 3'b000; end                                // SW
            4'b0110: begin branch_eq = 1'b1; rt_is_src = 1'b1; alu_op = 3'b001; end // BEQ
            4'b0111: begin branch_ne = 1'b1; rt_is_src = 1'b1; alu_op = 3'b001; end // BNE
            4'b1000: begin jump = 1'b1; end                                    // J
            4'b1111: begin halt = 1'b1; end                                    // HALT
            default: ;
        endcase
    end
endmodule
