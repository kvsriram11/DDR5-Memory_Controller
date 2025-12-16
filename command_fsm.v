module ddr5_command_fsm(
 input wire clk,
 input wire rst,
 input wire enable,
 input wire [16:0] address_line,
 input wire refresh_req,
 input wire trcd_done,
 input wire trp_done,
 input wire trfc_done,
 input wire data_done,
 input wire phy_ready,
 output reg cmd_valid,
 output reg [2:0] cmd_to_memory_controller,
 output reg [7:0] memory_chip,
 output reg [1:0] bank,
 output reg [1:0] bank_group,
 output reg [3:0] row_address,
 output reg [5:0] column_address,
 output reg command_type
);

localparam IDLE = 3'b000, ACTIVATE = 3'b001, READ = 3'b010, WRITE = 3'b011, PRECHARGE = 3'b100, REFRESH = 3'b101;

reg [2:0] curr_state, next_state;

always @(posedge clk or posedge rst) begin
  if (rst)
    curr_state <= IDLE;
  else
    curr_state <= next_state;
end

always @(*) begin
  next_state = curr_state;
  case (curr_state)
    IDLE: begin
      if (refresh_req)
        next_state = REFRESH;
      else if (enable && phy_ready)
        next_state = ACTIVATE;
    end
    ACTIVATE: if (trcd_done) next_state = (address_line[0] == 1'b0) ? READ : WRITE;
    READ, WRITE: if (data_done) next_state = PRECHARGE;
    PRECHARGE: if (trp_done) next_state = IDLE;
    REFRESH: if (trfc_done) next_state = IDLE;
  endcase
end

always @(posedge clk or posedge rst) begin
  if (rst) begin
    cmd_valid <= 0;
    cmd_to_memory_controller <= 3'b000;
    memory_chip <= 8'b0;
    bank_group <= 2'b0;
    bank <= 2'b0;
    row_address <= 4'b0;
    column_address <= 6'b0;
    command_type <= 1'b0;
  end else begin
    case (curr_state)
      IDLE: begin
        cmd_valid <= 0;
        cmd_to_memory_controller <= 3'b000;
        command_type <= address_line[0];
      end
      ACTIVATE: begin
        cmd_valid <= 1;
        cmd_to_memory_controller <= 3'b001;
        bank_group <= address_line[13:12];
        bank <= address_line[11:10];
        row_address <= address_line[9:6];
        case(address_line[16:14])
          3'b000: memory_chip <= 8'b00000001;
          3'b001: memory_chip <= 8'b00000010;
          3'b010: memory_chip <= 8'b00000100;
          3'b011: memory_chip <= 8'b00001000;
          3'b100: memory_chip <= 8'b00010000;
          3'b101: memory_chip <= 8'b00100000;
          3'b110: memory_chip <= 8'b01000000;
          3'b111: memory_chip <= 8'b10000000;
          default: memory_chip <= 8'b00000000;
        endcase
      end
      READ: begin
        cmd_valid <= 1;
        cmd_to_memory_controller <= 3'b010;
        column_address <= address_line[5:0];
      end
      WRITE: begin
        cmd_valid <= 1;
        cmd_to_memory_controller <= 3'b011;
        column_address <= address_line[5:0];
      end
      PRECHARGE: begin
        cmd_valid <= 1;
        cmd_to_memory_controller <= 3'b100;
      end
      REFRESH: begin
        cmd_valid <= 1;
        cmd_to_memory_controller <= 3'b101;
      end
      default: begin
        cmd_valid <= 0;
        cmd_to_memory_controller <= 3'b000;
      end
    endcase
  end
end
endmodule
