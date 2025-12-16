module clk_gen(
    output reg clk
);
    initial clk = 0;
    always #5 clk = ~clk;  // 100 MHz Clock
endmodule
