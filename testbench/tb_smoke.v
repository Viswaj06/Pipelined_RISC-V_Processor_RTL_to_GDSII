// Smoke test: ADDI, ADD, BEQ (taken), SW, LW, HALT

`timescale 1ns/1ps
module tb;
  reg clk = 0, rst_n = 0;
  always #5 clk = ~clk;
  wire [15:0] ia, da, dw, instr, dr;
  wire dwe;
  reg [15:0] imem [0:15];
  reg [15:0] dmem [0:15];
  assign instr = imem[ia[3:0]];
  assign dr    = dmem[da[3:0]];
  risc16_top dut (clk, rst_n, ia, instr, da, dw, dr, dwe);
  always @(posedge clk) if (dwe) dmem[da[3:0]] <= dw;
  integer k;
  initial begin
    for (k = 0; k < 16; k = k + 1) begin imem[k] = 16'hF000; dmem[k] = 0; end
    imem[0] = 16'h1205; // ADDI R1,R0,5
    imem[1] = 16'h1403; // ADDI R2,R0,3
    imem[2] = 16'h0650; // ADD  R3,R1,R2
    imem[3] = 16'h66C1; // BEQ  R3,R3,+1 (skips next)
    imem[4] = 16'h1807; // ADDI R4,R0,7  (must be skipped)
    imem[5] = 16'h5600; // SW   R3,[R0+0]
    imem[6] = 16'h4800; // LW   R4,[R0+0]
    imem[7] = 16'hF000; // HALT
    #22 rst_n = 1;
    #300;
    $display("mem[0]=%0d (exp 8)  R3=%0d (exp 8)  R4=%0d (exp 8)  pc=%0d (exp 7)",
             dmem[0], dut.u_rf.r[3], dut.u_rf.r[4], dut.pc);
    $finish;
  end
endmodule
