// tx_fifo.v - RISC-V 가 sw 로 넣은 바이트를 PC 시리얼로 내보내는 512바이트 FIFO (판단 없음)
//   wr 한 클럭 = 1바이트. 문자열 내용은 전부 RISC-V 프로그램이 만든다.
//   count 를 RISC-V 가 읽어 0 이 될 때까지 기다린 뒤 한 프레임(<= 512B)을 쓰므로 넘치지 않는다.
module tx_fifo #(
    parameter integer CLOCK_HZ  = 50000000,
    parameter integer BAUD_RATE = 115200
) (
    input  wire       clk,
    input  wire       reset,
    input  wire       wr,
    input  wire [7:0] din,
    output reg  [9:0] count,   // 아직 안 나간 바이트 수 (보내는 중인 1바이트 포함 안 함)
    output wire       tx
);
    reg [7:0] mem [0:511];
    reg [8:0] wp, rp;
    reg       t_start;
    reg [7:0] t_data;
    wire      t_busy;

    uart_tx #(.CLOCK_HZ(CLOCK_HZ), .BAUD_RATE(BAUD_RATE)) u_tx (
        .clk(clk), .reset(reset), .start(t_start), .data(t_data), .tx(tx), .busy(t_busy));

    wire push = wr && count != 10'd512;
    wire pop  = !t_start && !t_busy && count != 10'd0;

    always @(posedge clk) begin
        t_start <= 1'b0;
        if (push) mem[wp] <= din;
        t_data <= mem[rp];                 // M4K: 주소 다음 클럭에 데이터
        if (reset) begin
            wp <= 9'd0; rp <= 9'd0; count <= 10'd0;
        end else begin
            if (push) wp <= wp + 9'd1;
            if (pop) begin rp <= rp + 9'd1; t_start <= 1'b1; end
            count <= count + (push ? 10'd1 : 10'd0) - (pop ? 10'd1 : 10'd0);
        end
    end
endmodule
