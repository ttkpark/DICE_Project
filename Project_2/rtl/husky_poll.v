// husky_poll.v - HuskyLens(태그 인식 모드) REQUEST_BLOCKS 폴링 -> 블록 표(최대 8개)
// W13_HUSKY.v 의 파서를 그대로 쓰고, 첫 블록 하나가 아니라 응답의 모든 BLOCK 을 모은다.
//   1) POLL_CLKS 마다 55 AA 11 00 21 31 송신
//   2) INFO(0x29) 로 블록 수 n 을 받고, BLOCK(0x2A) n 개를 받으면 한 번에 공개(seq+1)
//   3) 비공개 뱅크에 쓰고, 완전한 응답을 받은 뒤 뱅크/seq/count를 한 클럭에 갱신
//   판단(좌표 -> 칸, 들어옴/빠짐)은 하지 않는다. 그건 RISC-V 프로그램이 한다.
module husky_poll #(
    parameter integer CLOCK_HZ     = 50000000,
    parameter integer BAUD_RATE    = 9600,
    parameter integer POLL_CLKS    = CLOCK_HZ / 10,  // 응답 뒤 100 ms 쉬고 다음 요청
    parameter integer TIMEOUT_CLKS = CLOCK_HZ / 2    // 500 ms 안에 다 못 받으면 err
) (
    input  wire        clk,
    input  wire        reset,
    input  wire        rx,
    output wire        tx,
    output reg  [15:0] seq,       // 공개할 때마다 +1
    output reg  [3:0]  count,     // 공개된 블록 수 (0..8)
    output reg         err,       // 마지막 요청 실패 (다음 완전한 응답으로 해제)
    input  wire [2:0]  rd_blk,
    input  wire [1:0]  rd_fld,    // 0 ID, 1 X, 2 Y, 3 W
    output wire [15:0] rd_val
);
    reg        s_start;
    reg  [7:0] s_data;
    wire       s_busy;
    wire [7:0] rx_data;
    wire       rx_valid, rx_err;

    uart_tx #(.CLOCK_HZ(CLOCK_HZ), .BAUD_RATE(BAUD_RATE)) u_tx (
        .clk(clk), .reset(reset), .start(s_start), .data(s_data), .tx(tx), .busy(s_busy));
    uart_rx #(.CLOCK_HZ(CLOCK_HZ), .BAUD_RATE(BAUD_RATE)) u_rx (
        .clk(clk), .reset(reset), .rx(rx), .data(rx_data), .valid(rx_valid), .frame_err(rx_err));

    localparam [1:0] S_WAIT = 2'd0, S_TX = 2'd1, S_RX = 2'd2, S_PUB = 2'd3;
    reg [1:0] st;

    // ---------------- frame parser (W13_HUSKY 와 동일) ----------------
    localparam [2:0] P_H0 = 3'd0, P_H1 = 3'd1, P_AD = 3'd2, P_LEN = 3'd3,
                     P_CMD = 3'd4, P_DAT = 3'd5, P_SUM = 3'd6;
    reg [2:0]  p_st;
    reg [7:0]  p_len, p_cmd, p_sum, p_cnt;
    reg [79:0] pl;
    reg        frame_ok, frame_bad;

    always @(posedge clk) begin
        frame_ok  <= 1'b0;
        frame_bad <= 1'b0;
        if (reset || st != S_RX) begin
            p_st <= P_H0;
        end else if (rx_err) begin
            frame_bad <= 1'b1;
            p_st      <= P_H0;
        end else if (rx_valid) begin
            p_sum <= p_sum + rx_data;
            case (p_st)
                P_H0:  if (rx_data == 8'h55) begin p_sum <= 8'h55; p_st <= P_H1; end
                P_H1:  p_st <= (rx_data == 8'hAA) ? P_AD  : P_H0;
                P_AD:  p_st <= (rx_data == 8'h11) ? P_LEN : P_H0;
                P_LEN: begin p_len <= rx_data; p_cnt <= 8'd0; p_st <= P_CMD; end
                P_CMD: begin
                    p_cmd <= rx_data;
                    if ((rx_data == 8'h29 || rx_data == 8'h2A) && p_len != 8'd10) begin
                        frame_bad <= 1'b1;
                        p_st      <= P_H0;
                    end else p_st <= (p_len == 8'd0) ? P_SUM : P_DAT;
                end
                P_DAT: begin
                    pl    <= {rx_data, pl[79:8]};
                    p_cnt <= p_cnt + 8'd1;
                    if (p_cnt == p_len - 8'd1) p_st <= P_SUM;
                end
                P_SUM: begin
                    frame_ok  <= (rx_data == p_sum) && (p_len == 8'd10);
                    frame_bad <= (rx_data != p_sum);
                    p_st      <= P_H0;
                end
                default: p_st <= P_H0;
            endcase
        end
    end

    // ---------------- 블록 표: seq 하위 비트가 공개 뱅크 선택 ----------------
    reg [15:0] blocks [0:63];    // {공개/수신 뱅크, blk, fld}
    wire write_bank = ~seq[0];  // 수신 중에는 공개된 뱅크에 쓰지 않는다.
    assign rd_val = ({1'b0, rd_blk} < count) ? blocks[{seq[0], rd_blk, rd_fld}] : 16'd0;

    function [7:0] req;
        input [2:0] i;
        case (i)
            3'd0: req = 8'h55; 3'd1: req = 8'hAA; 3'd2: req = 8'h11;
            3'd3: req = 8'h00; 3'd4: req = 8'h21; default: req = 8'h31;
        endcase
    endfunction

    reg [2:0]  idx;
    reg [25:0] timer;
    reg        got_info;
    reg [3:0]  want, got;
    wire [2:0] wblk = got[2:0];
    wire info_ready  = frame_ok && p_cmd == 8'h29;
    wire block_ready = frame_ok && p_cmd == 8'h2A;
    wire invalid_response = (info_ready && (got_info || pl[15:0] > 16'd8)) ||
                            (block_ready && !got_info);

    always @(posedge clk) begin
        s_start <= 1'b0;
        if (reset) begin
            st <= S_WAIT; timer <= 26'd0; idx <= 3'd0;
            seq <= 16'd0; count <= 4'd0; err <= 1'b0;
        end else begin
            case (st)
                S_WAIT: if (timer == POLL_CLKS - 1) begin
                    timer <= 26'd0; idx <= 3'd0; st <= S_TX;
                end else timer <= timer + 26'd1;

                S_TX: if (!s_start && !s_busy) begin
                    if (idx == 3'd6) begin
                        timer <= 26'd0; got_info <= 1'b0; got <= 4'd0; st <= S_RX;
                    end else begin
                        s_data <= req(idx); s_start <= 1'b1; idx <= idx + 3'd1;
                    end
                end

                S_RX: begin
                    timer <= timer + 26'd1;
                    if (frame_bad || invalid_response || timer == TIMEOUT_CLKS - 1) begin
                        err <= 1'b1; timer <= 26'd0; st <= S_WAIT;  // 직전 정상 응답 유지
                    end else if (info_ready) begin
                        want     <= pl[3:0];
                        got_info <= 1'b1;
                        if (pl[15:0] == 16'd0) st <= S_PUB;
                    end else if (block_ready) begin
                        blocks[{write_bank, wblk, 2'd0}] <= pl[79:64];  // ID
                        blocks[{write_bank, wblk, 2'd1}] <= pl[15:0];   // X 중심 (0..319)
                        blocks[{write_bank, wblk, 2'd2}] <= pl[31:16];  // Y 중심 (0..239)
                        blocks[{write_bank, wblk, 2'd3}] <= pl[47:32];  // W
                        got <= got + 4'd1;
                        if (got + 4'd1 == want) st <= S_PUB;
                    end
                end

                S_PUB: begin
                    count <= want;
                    seq   <= seq + 16'd1;
                    err   <= 1'b0;
                    timer <= 26'd0;
                    st    <= S_WAIT;
                end
            endcase
        end
    end
endmodule
