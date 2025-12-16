`timescale 1ns / 1ps

module tb_ddr_top;

    reg clk;
    reg rst_n;
    reg enable;
    reg [15:0] addr;
    reg [63:0] data_in;
    reg wr_en;
    reg rd_en;
    wire [63:0] data_out;
    wire ready;

    // Instantiate design under test
    ddr_top dut (
        .clk(clk),
        .rst_n(rst_n),
        .enable(enable),
        .addr(addr),
        .data_in(data_in),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .data_out(data_out),
        .ready(ready)
    );

    // Clock generator
    initial clk = 0;
    always #5 clk = ~clk;  // 100 MHz

    initial begin
        // Initialize all
        rst_n = 0; enable = 0; addr = 0; data_in = 0;
        wr_en = 0; rd_en = 0;
        #20;

        rst_n = 1;
        enable = 1;
        addr = 16'h9441;
        data_in = 64'hcafebabedeadbeef;

        // Write phase
        wr_en = 1;
        #10;
        wr_en = 0;

        // Small gap
        #20;

        // Read phase
        rd_en = 1;
        #10;
        rd_en = 0;

        #20;

        // Display output
        $display("Output: %h", data_out);  // Should show cafebabedeadbeef

        #10;
        $finish;
    end

endmodule
