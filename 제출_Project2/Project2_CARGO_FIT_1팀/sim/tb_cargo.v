`timescale 1ns/1ps
// tb_cargo.v - ISS 시나리오와 같은 HuskyLens 프레임/버튼을 P2_TOP(RTL 전체)에 넣고 PC 시리얼 출력을 파일로 저장
//   cargo_test.py --rtl N 이 만든 build/frames.vh 를 읽고, 출력은 build/rtl_out.txt (compare 는 run_sim.sh)
module tb_cargo;
    localparam integer BAUD = 115200, CPB = (50000000 + BAUD/2) / BAUD, BIT_NS = CPB * 20;
    reg clk = 0; always #10 clk = ~clk;
    reg rst_n = 0, hold = 0, s_rx = 1, key1_n = 1, key2_n = 1;
    wire s_tx, txd; wire [17:0] ledr; wire [8:0] ledg;
    wire [6:0] h0, h1, h2, h3, h4, h5, h6, h7;

    P2_TOP #(.SENSOR_BAUD_RATE(BAUD), .LOG_BAUD_RATE(BAUD), .POLL_CLKS(1500000),
             .TIMEOUT_CLKS(4000000), .DEBOUNCE_CLKS(4)) dut (
        .CLOCK_50(clk), .RESET_N(rst_n), .KEY1_N(key1_n), .KEY2_N(key2_n), .CPU_HOLD(hold),
        .SENSOR_RX(s_rx), .SENSOR_TX(s_tx), .UART_TXD(txd), .UART_RXD(1'b1), .LEDR(ledr), .LEDG(ledg),
        .HEX0(h0), .HEX1(h1), .HEX2(h2), .HEX3(h3), .HEX4(h4), .HEX5(h5), .HEX6(h6), .HEX7(h7));

    wire [7:0] req_d, log_d; wire req_v, log_v, e1, e2;
    uart_rx #(.BAUD_RATE(BAUD)) m_req (.clk(clk), .reset(!rst_n), .rx(s_tx), .data(req_d), .valid(req_v), .frame_err(e1));
    uart_rx #(.BAUD_RATE(BAUD)) m_log (.clk(clk), .reset(!rst_n), .rx(txd), .data(log_d), .valid(log_v), .frame_err(e2));

    integer fo, nreq = 0, n, i;
    reg [15:0] ids [0:7], xs [0:7], ys [0:7];
    always @(posedge clk) if (log_v) $fwrite(fo, "%c", log_d);
    always @(posedge clk) if (req_v) nreq = nreq + 1;

    task send_byte(input [7:0] b); integer k; begin
        s_rx = 0; #(BIT_NS);
        for (k = 0; k < 8; k = k + 1) begin s_rx = b[k]; #(BIT_NS); end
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
    task send_tags; begin
        send_frame(8'h29, n, n, 16'd0, 16'd0, 16'd0);
        for (i = 0; i < n; i = i + 1) send_frame(8'h2A, xs[i], ys[i], 16'd30, 16'd30, ids[i]);
    end endtask
    task press1; begin key1_n = 0; #2000; key1_n = 1; #2000; end endtask
    task press2; begin key2_n = 0; #2000; key2_n = 1; #2000; end endtask

    initial begin
        fo = $fopen("rtl_out.txt", "wb");
        #200 rst_n = 1;
`include "frames.vh"
        #30_000_000;
        $display("LEDR=%h LEDG=%b", ledr, ledg);
        $fclose(fo);
        $finish;
    end
endmodule
