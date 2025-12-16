module ddr5_phy (
    input         clk,
    input         rst_n,
    input  [63:0] ctrl_data_in,
    input         ctrl_write_en,
    input         ctrl_read_en,
    output [7:0]  dq_out,
    output        dqs_out,
    input  [7:0]  dq_in,
    input         dqs_in,
    output [63:0] ctrl_data_out,
    output        ctrl_ready
);

    wire [7:0] serialized_data;
    wire [63:0] deserialized_data;
    wire [3:0] delay_ctrl;

    serializer ser (
        .clk(clk),
        .rst_n(rst_n),
        .parallel_data(ctrl_data_in),
        .write_en(ctrl_write_en),
        .serial_out(serialized_data),
        .dqs_out(dqs_out)
    );

    deserializer des (
        .clk(clk),
        .rst_n(rst_n),
        .serial_in(dq_in),
        .dqs_in(dqs_in),
        .read_en(ctrl_read_en),
        .parallel_out(deserialized_data)
    );

    dll_delay_control delay_ctrl_inst (
        .clk(clk),
        .rst_n(rst_n),
        .delay_setting(delay_ctrl)
    );

    training_controller train_ctrl (
        .clk(clk),
        .rst_n(rst_n),
        .start(ctrl_write_en | ctrl_read_en),
        .delay_ctrl(delay_ctrl),
        .ready(ctrl_ready)
    );

    assign dq_out = serialized_data;
    assign ctrl_data_out = deserialized_data;

endmodule