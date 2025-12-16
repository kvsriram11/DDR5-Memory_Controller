module clk_gen (
 input wire clk_in,
 input wire rst_n,
 input wire clk_en,
 input wire rd_dqs_en,
 input wire wr_dqs_en,
 output reg clk_p,
 output reg clk_n,
 output reg dqs_p,
 output reg dqs_n,
 output reg dqs_en
);

parameter IDLE = 3'b000, CLK_ACTIVE = 3'b001, WR_DQS = 3'b010, RD_DQS = 3'b011, DQS_OFF = 3'b100;
reg [2:0] current_state, next_state;

always @(posedge clk_in or negedge rst_n) begin
  if (!rst_n) current_state <= IDLE;
  else current_state <= next_state;
end

always @(*) begin
  case (current_state)
    IDLE: next_state = clk_en ? CLK_ACTIVE : IDLE;
    CLK_ACTIVE: next_state = wr_dqs_en ? WR_DQS : (rd_dqs_en ? RD_DQS : CLK_ACTIVE);
    WR_DQS: next_state = wr_dqs_en ? WR_DQS : DQS_OFF;
    RD_DQS: next_state = rd_dqs_en ? RD_DQS : DQS_OFF;
    DQS_OFF: next_state = CLK_ACTIVE;
    default: next_state = IDLE;
  endcase
end

always @(posedge clk_in or negedge rst_n) begin
  if (!rst_n) begin
    clk_p <= 0; clk_n <= 1; dqs_p <= 0; dqs_n <= 1; dqs_en <= 0;
  end else begin
    if (current_state != IDLE) begin
      clk_p <= ~clk_p;
      clk_n <= ~clk_n;
    end
    case (current_state)
      WR_DQS, RD_DQS: begin
        dqs_p <= ~dqs_p;
        dqs_n <= ~dqs_n;
        dqs_en <= 1;
      end
      default: dqs_en <= 0;
    endcase
  end
end
endmodule
