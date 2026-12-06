// Sign-extends imm6 (instr[5:0]) or the 12-bit jump offset (instr[11:0])
module imm_gen (
    input  [15:0] instr,
    input         is_jump,
    output [15:0] imm
);
    assign imm = is_jump ? {{4{instr[11]}}, instr[11:0]}
                         : {{10{instr[5]}}, instr[5:0]};
endmodule
