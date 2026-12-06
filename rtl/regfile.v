// 8 x 16-bit register file: two asynchronous read ports, one synchronous write port.
// R0 is hard-wired to zero (reads 0, writes ignored).
module regfile (
    input         clk,
    input         we,
    input  [2:0]  ra1,
    input  [2:0]  ra2,
    input  [2:0]  wa,
    input  [15:0] wd,
    output [15:0] rd1,
    output [15:0] rd2
);
    reg [15:0] r [1:7];

    assign rd1 = (ra1 == 3'd0) ? 16'h0000 : r[ra1];
    assign rd2 = (ra2 == 3'd0) ? 16'h0000 : r[ra2];

    always @(posedge clk)
        if (we && wa != 3'd0)
            r[wa] <= wd;
endmodule
