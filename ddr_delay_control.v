module dll_delay_control (
    input        clk,
    input        rst_n,
    output [3:0] delay_setting
);

    reg [3:0] delay;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            delay <= 4'd0;
        else
            delay <= delay + 1;
    end

    assign delay_setting = delay;
endmodule
