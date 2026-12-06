// Single-cycle 16-bit RISC core. Instruction and data memories are outside.
// ASSUMED sub-module ports (rename here if yours differ):
//   regfile : clk, we, ra1, ra2, wa, wd, rd1, rd2
//   alu     : a, b, op[2:0], y
module risc16_top (
    input         clk,
    input         rst_n,
    output [15:0] imem_addr,
    input  [15:0] imem_data,
    output [15:0] dmem_addr,
    output [15:0] dmem_wdata,
    input  [15:0] dmem_rdata,
    output        dmem_we
);
    reg  [15:0] pc;
    wire [15:0] instr = imem_data;
    assign imem_addr  = pc;

    // control
    wire       reg_write, alu_src, mem_write, mem_to_reg;
    wire       branch_eq, branch_ne, jump, halt, rt_is_src;
    wire [2:0] alu_op;

    control_unit u_ctrl (
        .opcode(instr[15:12]), .funct(instr[2:0]),
        .reg_write(reg_write), .alu_src(alu_src), .mem_write(mem_write),
        .mem_to_reg(mem_to_reg), .branch_eq(branch_eq), .branch_ne(branch_ne),
        .jump(jump), .halt(halt), .rt_is_src(rt_is_src), .alu_op(alu_op)
    );

    // immediate
    wire [15:0] imm;
    imm_gen u_imm (.instr(instr), .is_jump(jump), .imm(imm));

    // register file
    wire [2:0]  ra1 = instr[8:6];
    wire [2:0]  ra2 = rt_is_src ? instr[11:9] : instr[5:3];
    wire [2:0]  wa  = instr[11:9];
    wire [15:0] rd1, rd2, wd;

    regfile u_rf (
        .clk(clk), .we(reg_write), .ra1(ra1), .ra2(ra2),
        .wa(wa), .wd(wd), .rd1(rd1), .rd2(rd2)
    );

    // ALU
    wire [15:0] alu_b = alu_src ? imm : rd2;
    wire [15:0] alu_y;
    alu u_alu (.a(rd1), .b(alu_b), .op(alu_op), .y(alu_y));

   
    wire eq = (rd1 == rd2);

    // memory and write-back
    assign dmem_addr  = alu_y;
    assign dmem_wdata = rd2;
    assign dmem_we    = mem_write;
    assign wd         = mem_to_reg ? dmem_rdata : alu_y;

    // next PC
    wire [15:0] pc_plus1    = pc + 16'd1;
    wire        take_branch = (branch_eq & eq) | (branch_ne & ~eq);
    wire [15:0] target      = pc_plus1 + imm;

    always @(posedge clk) begin
        if (!rst_n)                  pc <= 16'd0;
        else if (halt)               pc <= pc;
        else if (jump | take_branch) pc <= target;
        else                         pc <= pc_plus1;
    end
endmodule


