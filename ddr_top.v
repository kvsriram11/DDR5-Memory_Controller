module ddr_top (
    input clk,
    input rst_n,
    input enable,
    input [15:0] addr,
    input [63:0] data_in,
    input wr_en,
    input rd_en,
    output reg [63:0] data_out,
    output reg ready
);

    reg [63:0] mem [0:65535];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            data_out <= 64'd0;
            ready <= 0;
        end else if (enable) begin
            if (wr_en) begin
                mem[addr] <= data_in;
                ready <= 1;
            end else if (rd_en) begin
                data_out <= mem[addr];
                ready <= 1;
            end else begin
                ready <= 0;
            end
        end
    end
endmodule
