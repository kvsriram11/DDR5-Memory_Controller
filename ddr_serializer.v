module serializer (
    input         clk,
    input         rst_n,
    input  [63:0] parallel_data,
    input         write_en,
    output [7:0]  serial_out,
    output        dqs_out
);

    reg [63:0] shift_reg;
    reg [2:0]  count;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            shift_reg <= 64'd0;
            count <= 3'd0;
        end else if (write_en) begin
            shift_reg <= parallel_data;
            count <= 3'd0;
        end else if (count < 8) begin
            shift_reg <= shift_reg << 8;
            count <= count + 1;
        end
    end

    assign serial_out = shift_reg[63:56];
    assign dqs_out = clk; // simplified
endmodule