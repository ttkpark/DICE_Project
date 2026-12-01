`timescale 1ns/1ps
// tb_p2.v - 가짜 HuskyLens(태그 모드) 로 P2_TOP 전체(RISC-V 프로그램 포함)를 돌려 위치 판정 확인
//   f0~3   태그1 (40,60)->칸0, 태그2 (200,180)->칸6         => IN ID1 SLOT0, IN ID2 SLOT6
//   f4     태그1 한 프레임 놓침                             => 아무 이벤트 없어야 함 (흔들림 거르기)
//   f5~7   다시 둘 다
//   f8~11  태그1 이 (300,60)->칸3 으로 이동                 => OUT ID1 SLOT0, IN ID1 SLOT3
//   f12~15 태그 없음                                       => OUT ID1 SLOT3, OUT ID2 SLOT6
//   f16~19 RISC-V 잡음(SW0), 태그5 (100,200)->칸5          => HuskyLens 표는 갱신되지만 출력 없음
//   f20~23 RISC-V 풀어줌                                   => IN ID5 SLOT5
module tb_p2;
    localparam integer BAUD = 115200, CPB = (50000000 + BAUD/2) / BAUD, BIT_NS = CPB * 20;
    reg clk = 0; always #10 clk = ~clk;
    reg rst_n = 0, hold = 0, s_rx = 1;
    wire s_tx, txd; wire [17:0] ledr; wire [8:0] ledg;
    wire [6:0] h0, h1, h2, h3, h4, h5, h6, h7;
    integer fails = 0, f;

    P2_TOP #(.SENSOR_BAUD_RATE(BAUD), .LOG_BAUD_RATE(BAUD), .POLL_CLKS(5000),
             .TIMEOUT_CLKS(2000000), .PROGRAM_HEX("slot_track.hex")) dut (
        .CLOCK_50(clk), .RESET_N(rst_n), .CPU_HOLD(hold), .SENSOR_RX(s_rx), .SENSOR_TX(s_tx),
        .UART_TXD(txd), .LEDR(ledr), .LEDG(ledg),
        .HEX0(h0), .HEX1(h1), .HEX2(h2), .HEX3(h3), .HEX4(h4), .HEX5(h5), .HEX6(h6), .HEX7(h7));

    wire [7:0] req_d, log_d; wire req_v, log_v, e1, e2;
    uart_rx #(.BAUD_RATE(BAUD)) m_req (.clk(clk), .reset(!rst_n), .rx(s_tx), .data(req_d), .valid(req_v), .frame_err(e1));
    uart_rx #(.BAUD_RATE(BAUD)) m_log (.clk(clk), .reset(!rst_n), .rx(txd), .data(log_d), .valid(log_v), .frame_err(e2));

    // PC 시리얼 줄 모으기
    reg [8*16-1:0] line = 0, got [0:15]; integer nl = 0;
    always @(posedge clk) if (log_v) begin
        if (log_d == 8'h0A) begin got[nl] = line; nl = nl + 1; $display("  log: %0s", line); line = 0; end
        else if (log_d != 8'h0D) line = {line[8*15-1:0], log_d};
    end

    integer nreq = 0;
    always @(posedge clk) if (req_v) nreq = nreq + 1;

    task send_byte(input [7:0] b); integer i; begin
        s_rx = 0; #(BIT_NS);
        for (i = 0; i < 8; i = i + 1) begin s_rx = b[i]; #(BIT_NS); end
        s_rx = 1; #(BIT_NS);
    end endtask
    task send_frame(input [7:0] cmd, input [15:0] a, b, c, d, e); reg [7:0] s; begin
        s = 8'h55 + 8'hAA + 8'h11 + 8'h0A + cmd + a[7:0] + a[15:8] + b[7:0] + b[15:8]
            + c[7:0] + c[15:8] + d[7:0] + d[15:8] + e[7:0] + e[15:8];
        send_byte(8'h55); send_byte(8'hAA); send_byte(8'h11); send_byte(8'h0A); send_byte(cmd);
        send_byte(a[7:0]); send_byte(a[15:8]); send_byte(b[7:0]); send_byte(b[15:8]);
        send_byte(c[7:0]); send_byte(c[15:8]); send_byte(d[7:0]); send_byte(d[15:8]);
        send_byte(e[7:0]); send_byte(e[15:8]); send_byte(s);
    end endtask
    task wait_req; begin wait (nreq >= 6); nreq = 0; #(BIT_NS); end endtask
    task info(input [15:0] n);                 send_frame(8'h29, n, 16'd3, 16'd0, 16'd0, 16'd0); endtask
    task tag(input [15:0] id, x, y);           send_frame(8'h2A, x, y, 16'd30, 16'd30, id);      endtask

    task check_digits(input [31:0] exp, input [17:0] exp_led); integer i; reg [31:0] d; begin
        for (i = 0; i < 8; i = i + 1) d[4*i +: 4] = dut.digit[i];
        if (d !== exp || ledr !== exp_led) begin
            $display("FAIL digits=%h (exp %h) LEDR=%h (exp %h)", d, exp, ledr, exp_led); fails = fails + 1;
        end else $display("ok   slot7..0 = %h  LEDR = %b", d, ledr[7:0]);
    end endtask

    task expect_line(input integer i, input [8*16-1:0] exp); begin
        if (got[i] !== exp) begin $display("FAIL line %0d = '%0s' (exp '%0s')", i, got[i], exp); fails = fails + 1; end
    end endtask

    reg [15:0] seq0;
    initial begin
        #200 rst_n = 1;
        for (f = 0; f < 24; f = f + 1) begin
            wait_req;
            if (f == 8)  begin check_digits(32'h0200_0001, 18'h41); if (nl != 2) begin $display("FAIL f4 flicker made an event (nl=%0d)", nl); fails = fails + 1; end end
            if (f == 12) check_digits(32'h0200_1000, 18'h48);
            if (f == 16) begin check_digits(32'h0000_0000, 18'h00); hold = 1; seq0 = dut.h_seq; end
            if (f == 20) begin
                check_digits(32'h0000_0000, 18'h00);
                if (dut.h_seq - seq0 != 4) begin $display("FAIL HuskyLens table not updated during hold"); fails = fails + 1; end
                else $display("ok   RISC-V held: HuskyLens table updated 4x, no slot output or event (nl=%0d)", nl);
                hold = 0;
            end
            if (f < 4 || (f >= 5 && f < 8)) begin info(2); tag(1, 40, 60);  tag(2, 200, 180); end
            else if (f == 4)                begin info(1); tag(2, 200, 180); end
            else if (f < 12)                begin info(2); tag(1, 300, 60); tag(2, 200, 180); end
            else if (f < 16)                info(0);
            else                            begin info(1); tag(5, 100, 200); end
        end
        wait_req;
        #(BIT_NS * 200);
        check_digits(32'h0050_0000, 18'h20);
        if (nl != 7) begin $display("FAIL line count %0d (exp 7)", nl); fails = fails + 1; end
        expect_line(0, "IN  ID1 SLOT0");
        expect_line(1, "IN  ID2 SLOT6");
        expect_line(2, "OUT ID1 SLOT0");
        expect_line(3, "IN  ID1 SLOT3");
        expect_line(4, "OUT ID1 SLOT3");
        expect_line(5, "OUT ID2 SLOT6");
        expect_line(6, "IN  ID5 SLOT5");
        if (fails == 0) $display("PASS"); else $display("FAILED %0d", fails);
        $finish;
    end
endmodule
