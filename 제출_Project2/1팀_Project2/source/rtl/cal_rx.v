// cal_rx.v - PC -> DE2 수신 (RS-232 UART_RXD, 115200 8N1). 판단 없음: 받은 값을 MMIO 로 보여 줄 뿐.
//   줄 형식: 'K'(카메라 보정값) 또는 'J'(배송 리스트) + 값 N개(각 16진 3자리, 대문자) + '\n'   ('\r' 은 무시)
//   머리글자도 값과 함께 공개(hdr). 값을 어디에 쓸지는 RISC-V 가 hdr 을 보고 정한다.
//   N개가 모두 오고 줄이 끝나면 한 번에 공개하고 seq+1. 형식이 틀린 줄은 통째로 버린다(공개값 유지).
//   RISC-V 가 seq 변화를 보고 값을 DMEM 경계 표(QB, QC, CALX)로 복사한 뒤 'K' 줄로 되돌려 보낸다.
module cal_rx #(
    parameter integer CLOCK_HZ  = 50000000,
    parameter integer BAUD_RATE = 115200,
    parameter integer N         = 27
) (
    input  wire        clk,
    input  wire        reset,
    input  wire        rx,
    output reg  [7:0]  seq,      // 공개할 때마다 +1
    output reg  [7:0]  hdr,      // 공개한 줄의 머리글자 ('K' / 'J')
    input  wire [4:0]  rd_idx,
    output wire [11:0] rd_val
);
    wire [7:0] d;
    wire       v, fe;
    uart_rx #(.CLOCK_HZ(CLOCK_HZ), .BAUD_RATE(BAUD_RATE)) u_rx (
        .clk(clk), .reset(reset), .rx(rx), .data(d), .valid(v), .frame_err(fe));

    reg [11:0] stage [0:N-1];    // 받는 중
    reg [11:0] val   [0:N-1];    // 공개
    reg [7:0]  acc;
    reg [1:0]  nd;               // 지금 값에서 받은 자리 수
    reg [5:0]  idx;              // 받은 값 수
    reg        on;               // 'K' / 'J' 뒤 정상 진행 중
    reg [7:0]  h;                // 받는 중인 줄의 머리글자

    wire       is_dec = d >= "0" && d <= "9";
    wire       is_hex = d >= "A" && d <= "F";
    wire [3:0] nib    = is_dec ? d[3:0] : d[3:0] + 4'd9;

    integer i;
    always @(posedge clk) begin
        if (reset) begin
            seq <= 8'd0;
            hdr <= "K";
            on  <= 1'b0;
        end else if (fe) begin
            on <= 1'b0;
        end else if (v) begin
            if (d == "K" || d == "J") begin
                on  <= 1'b1;
                h   <= d;
                idx <= 6'd0;
                nd  <= 2'd0;
                acc <= 8'd0;
            end else if (on && (is_dec || is_hex) && idx < N) begin
                if (nd == 2'd2) begin
                    stage[idx] <= {acc, nib};
                    idx <= idx + 6'd1;
                    nd  <= 2'd0;
                end else begin
                    acc <= {acc[3:0], nib};
                    nd  <= nd + 2'd1;
                end
            end else if (on && d == "\n" && idx == N && nd == 2'd0) begin
                for (i = 0; i < N; i = i + 1) val[i] <= stage[i];
                hdr <= h;
                seq <= seq + 8'd1;
                on  <= 1'b0;
            end else if (d != "\r") begin
                on <= 1'b0;
            end
        end
    end

    assign rd_val = rd_idx < N ? val[rd_idx] : 12'd0;
endmodule
