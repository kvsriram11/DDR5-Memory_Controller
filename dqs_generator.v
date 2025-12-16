module dqs_generator_fsm (
    input  wire clk,
    input  wire rst,
    input  wire write_cmd,
    input  wire read_cmd,
    output wire dqs_p,
    output wire dqs_n,
    output wire dq,
    output reg  wr_act,
    output reg  rd_act
);

    parameter IDLE = 2'b00, WRITE = 2'b01, READ = 2'b10;
    reg [1:0] current_state, next_state;
    reg toggle;
    reg drive_enable;
    reg dq_reg;

    always @(posedge clk or posedge rst) begin
        if (rst)
            current_state <= IDLE;
        else
            current_state <= next_state;
    end

    always @(*) begin
        case (current_state)
            IDLE: next_state = write_cmd ? WRITE : (read_cmd ? READ : IDLE);
            WRITE: next_state = write_cmd ? WRITE : IDLE;
            READ: next_state = read_cmd ? READ : IDLE;
            default: next_state = IDLE;
        endcase
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            toggle <= 0;
            drive_enable <= 0;
            dq_reg <= 0;
            wr_act <= 0;
            rd_act <= 0;
        end else begin
            case (next_state)
                WRITE: begin
                    toggle <= ~toggle;
                    drive_enable <= 1;
                    dq_reg <= ~dq_reg;
                    wr_act <= 1;
                    rd_act <= 0;
                end
                READ: begin
                    toggle <= 0;
                    drive_enable <= 0;
                    dq_reg <= 1'bz;
                    wr_act <= 0;
                    rd_act <= 1;
                end
                IDLE: begin
                    toggle <= 0;
                    drive_enable <= 0;
                    dq_reg <= 1'bz;
                    wr_act <= 0;
                    rd_act <= 0;
                end
            endcase
        end
    end

    assign dqs_p = drive_enable ? toggle : 1'bz;
    assign dqs_n = drive_enable ? ~toggle : 1'bz;
    assign dq = drive_enable ? dq_reg : 1'bz;
endmodule