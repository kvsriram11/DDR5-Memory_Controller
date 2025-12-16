module deserializer (
    input         clk,
    input         rst_n,
    input  [7:0]  serial_in,
    input         dqs_in,
    input         read_en,
    output reg [63:0] parallel_out
);

    reg [63:0] buffer;
    reg [2:0]  byte_index;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            buffer       <= 64'd0;
            byte_index   <= 0;
            parallel_out <= 64'd0;
        end else if (read_en) begin
            buffer       <= 64'd0;
            byte_index   <= 0;
        end else if (byte_index < 8) begin
            buffer <= {serial_in, buffer[63:8]};  // shift LEFT instead of right
            byte_index <= byte_index + 1;
            if (byte_index == 7)
                parallel_out <= {serial_in, buffer[63:8]};
        end
    end

endmodule
