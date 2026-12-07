// tb_cal_rx.v - cal_rx 가 K(보정값)와 J(배송 리스트) 줄을 받아 머리글자·값을 공개하는지, 틀린 줄은 버리는지.
//   vlog rtl/uart_rx.v rtl/cal_rx.v sim/tb_cal_rx.v ; vsim -c tb_cal_rx -do "run -all; quit -f"
//   빠르게 돌리려고 한 비트 = 10 클럭 (CLOCK_HZ 1_152_000, 115200 bps).
`timescale 1ns/1ps
module tb_cal_rx;
    reg clk = 0, reset = 1, rx = 1;
    always #5 clk = ~clk;
    wire [7:0]  seq, hdr;
    reg  [4:0]  idx = 0;
    wire [11:0] val;
    cal_rx #(.CLOCK_HZ(1152000), .BAUD_RATE(115200)) dut (
        .clk(clk), .reset(reset), .rx(rx), .seq(seq), .hdr(hdr), .rd_idx(idx), .rd_val(val));

    integer errors = 0, k;
    task send_byte(input [7:0] b);
        integer i;
        begin
            rx = 0; repeat (10) @(posedge clk);
            for (i = 0; i < 8; i = i + 1) begin rx = b[i]; repeat (10) @(posedge clk); end
            rx = 1; repeat (12) @(posedge clk);
        end
    endtask
    task send_line(input [8*82-1:0] s, input integer n);    // 82 글자 줄 s 의 앞 n 글자 + '\n'
        integer i;
        begin
            for (i = 81; i > 81 - n; i = i - 1) send_byte(s[8*i +: 8]);
            send_byte(8'h0A);
            repeat (5) @(posedge clk);
        end
    endtask
    task expect_val(input integer i, input integer v);
        begin
            idx = i; #1;
            if (val !== v) begin errors = errors + 1; $display("FAIL 값[%0d] = %0d, 기대 %0d", i, val, v); end
        end
    endtask

    // 대시보드 시연 리스트와 같은 J 줄: 4, C X A B, (빈칸), PINS 2, PALLOW 1, 나머지 0
    localparam [8*82-1:0] JLINE = {"J", "004000001002003000002001", {19{"000"}}};
    // K 줄: 값 k = k+100 (16진 3자리)
    reg [8*82-1:0] kline;
    initial begin
        kline[8*81 +: 8] = "K";
        for (k = 0; k < 27; k = k + 1) begin
            kline[8*(80 - 3*k) +: 8] = "0";
            kline[8*(79 - 3*k) +: 8] = ((k + 100) >> 4) < 10 ? "0" + ((k + 100) >> 4) : "A" + ((k + 100) >> 4) - 10;
            kline[8*(78 - 3*k) +: 8] = ((k + 100) & 15) < 10 ? "0" + ((k + 100) & 15) : "A" + ((k + 100) & 15) - 10;
        end
        repeat (5) @(posedge clk);
        reset = 0;
        repeat (20) @(posedge clk);

        send_line(JLINE, 82);
        if (seq !== 1 || hdr !== "J") begin errors = errors + 1; $display("FAIL J 공개 seq=%0d hdr=%s", seq, hdr); end
        expect_val(0, 4); expect_val(1, 0); expect_val(2, 1); expect_val(3, 2); expect_val(4, 3);
        expect_val(6, 2); expect_val(7, 1); expect_val(26, 0);

        send_line(kline, 82);
        if (seq !== 2 || hdr !== "K") begin errors = errors + 1; $display("FAIL K 공개 seq=%0d hdr=%s", seq, hdr); end
        expect_val(0, 100); expect_val(26, 126);

        send_line(JLINE, 60);                              // 값이 모자란 J 줄: 버리고 K 공개값 유지
        if (seq !== 2 || hdr !== "K") begin errors = errors + 1; $display("FAIL 짧은 줄 공개됨 seq=%0d hdr=%s", seq, hdr); end
        expect_val(0, 100);

        if (errors == 0) $display("CAL_RX PASS");
        else $display("CAL_RX FAIL %0d", errors);
        $finish;
    end
endmodule
