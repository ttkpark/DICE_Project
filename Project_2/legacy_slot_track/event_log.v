// event_log.v - RISC-V 가 쓴 이벤트 워드를 PC 시리얼 한 줄로 찍는 프린터 (판단 없음)
//   ev = {kind[1:0], id[3:0], slot[3:0]}  kind 1 = IN, 2 = OUT
//   출력 예: "IN  ID1 SLOT6\r\n", "OUT ID1 SLOT0\r\n"
//   16칸 FIFO: 한 프레임에 8칸 x (OUT+IN) = 최대 16개라 RISC-V 가 기다릴 일이 없다. 넘치면 버림.
module event_log #(
    parameter integer CLOCK_HZ  = 50000000,
    parameter integer BAUD_RATE = 115200
) (
    input  wire       clk,
    input  wire       reset,
    input  wire       wr,
    input  wire [9:0] ev,
    output wire       tx
);
    reg [9:0] fifo [0:15];
    reg [3:0] wp, rp;
    reg [4:0] n;
    reg       busy_line;
    reg [9:0] cur;
    reg [3:0] idx;
    reg       t_start;
    reg [7:0] t_data;
    wire      t_busy;

    uart_tx #(.CLOCK_HZ(CLOCK_HZ), .BAUD_RATE(BAUD_RATE)) u_tx (
        .clk(clk), .reset(reset), .start(t_start), .data(t_data), .tx(tx), .busy(t_busy));

    function [7:0] hx;
        input [3:0] v;
        hx = (v < 4'd10) ? (8'h30 + v) : (8'h37 + v);
    endfunction

    wire is_out = (cur[9:8] == 2'd2);
    reg [7:0] ch;
    always @(*) begin
        case (idx)
            4'd0:  ch = is_out ? "O" : "I";
            4'd1:  ch = is_out ? "U" : "N";
            4'd2:  ch = is_out ? "T" : " ";
            4'd3:  ch = " ";
            4'd4:  ch = "I";
            4'd5:  ch = "D";
            4'd6:  ch = hx(cur[7:4]);
            4'd7:  ch = " ";
            4'd8:  ch = "S";
            4'd9:  ch = "L";
            4'd10: ch = "O";
            4'd11: ch = "T";
            4'd12: ch = hx(cur[3:0]);
            4'd13: ch = 8'h0D;
            default: ch = 8'h0A;
        endcase
    end

    wire pop = !busy_line && (n != 5'd0);
    always @(posedge clk) begin
        t_start <= 1'b0;
        if (reset) begin
            wp <= 4'd0; rp <= 4'd0; n <= 5'd0; busy_line <= 1'b0; idx <= 4'd0;
        end else begin
            if (wr && n != 5'd16) begin fifo[wp] <= ev; wp <= wp + 4'd1; end
            n <= n + ((wr && n != 5'd16) ? 5'd1 : 5'd0) - (pop ? 5'd1 : 5'd0);
            if (pop) begin
                cur <= fifo[rp]; rp <= rp + 4'd1; busy_line <= 1'b1; idx <= 4'd0;
            end else if (busy_line && !t_start && !t_busy) begin
                t_data <= ch; t_start <= 1'b1;
                if (idx == 4'd14) busy_line <= 1'b0; else idx <= idx + 4'd1;
            end
        end
    end
endmodule
