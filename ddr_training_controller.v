module training_controller (
    input        clk,
    input        rst_n,
    input        start,
    output [3:0] delay_ctrl,
    output reg   ready
);

    reg [2:0] state;
    reg [3:0] delay;

    localparam IDLE = 3'd0,
               INIT = 3'd1,
               TRAIN = 3'd2,
               DONE = 3'd3;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            delay <= 4'd0;
            ready <= 0;
        end else begin
            case (state)
                IDLE: if (start) state <= INIT;
                INIT: begin delay <= 4'd5; state <= TRAIN; end
                TRAIN: begin
                    delay <= delay - 1;
                    if (delay == 0) state <= DONE;
                end
                DONE: ready <= 1;
            endcase
        end
    end

    assign delay_ctrl = delay;
endmodule
