// P2_TOP.v - CARGO FIT DE2 최상위: P1 5단 RISC-V CORE + HuskyLens 블록 표 + MMIO
//
// 역할 분담 (README_역할분담.md 와 같은 내용)
//   HuskyLens : 태그 ID 와 화면 좌표(x, y)                     -> 센서 정보 획득
//   husky_poll: 응답을 표로 옮겨 놓음 (판단 없음)
//   RISC-V    : 좌표 -> 격자, 택배 식별, 적재 위치 탐색(테트리스), 하차 경로 검사, 재배치,
//               배송 상태·오하차·픽업·진행률, LED/HEX 값, PC 시리얼 문자열 전부 (sw/cargo.s)
//   tx_fifo   : RISC-V 가 쓴 바이트를 시리얼로 내보낼 뿐
//   -> SW0 으로 RISC-V 만 잡아 두면 HuskyLens 표(LEDG0)는 계속 갱신되지만 나머지 출력은 전부 멈춘다.
//
// 메모리 맵 (MMIO 는 lw/sw xN, off(x0) 한 명령에 닿도록 0xFFFFF800~)
//   0x0000 ~ 0x1FFF  DMEM 2048 word (cargo_data.hex 로 표·상수 초기화)
//   읽기  -2048 SEQ    HuskyLens 표 공개마다 +1
//         -2044 COUNT  블록 수 0..8
//         -2040 ERR    수신 오류/타임아웃이면 1, 다음 완전한 응답까지 유지
//         -2036 KEY1   인계 버튼 누른 횟수 (8bit, 계속 증가)
//         -2032 KEY2   모드 버튼 누른 횟수
//         -2028 CYCLE  50 MHz 자유 카운터 (성능 측정)
//         -2024 TXCNT  시리얼 FIFO 에 남은 바이트
//         -2020 CALSEQ PC 보정값/배송 리스트(cal_rx) 공개마다 +1
//         -2016 CALHDR 마지막으로 공개한 줄의 머리글자 (K 보정값, J 배송 리스트)
//         -1792 + 16*i + {0,4,8,12}  블록 i 의 ID, X, Y, W
//         -1664 + 4*k  PC 보정값 k (0..26: QB 12, QC 12, XPAD, PB1, PB2)
//   쓰기  -1024 + 4*s  HEX 숫자 (s = 0 이 HEX7). 0..15 = 16진 글자, 16 이상 = 꺼짐
//         -960         LEDR[17:0]
//         -956         LEDG[8:1] (LEDG0 은 HuskyLens 갱신 표시로 회로가 씀)
//         -948         TXD 1바이트
module P2_TOP #(
    parameter integer CLOCK_HZ         = 50000000,
    parameter integer SENSOR_BAUD_RATE = 9600,
    parameter integer LOG_BAUD_RATE    = 115200,
    parameter integer POLL_CLKS        = CLOCK_HZ / 20,
    parameter integer TIMEOUT_CLKS     = CLOCK_HZ / 2,
    parameter integer DEBOUNCE_CLKS    = CLOCK_HZ / 100,
    parameter         PROGRAM_HEX      = "cargo.hex",
    parameter         DATA_HEX         = "cargo_data.hex"
) (
    input  wire        CLOCK_50,
    input  wire        RESET_N,       // KEY0
    input  wire        KEY1_N,        // 인계 확인
    input  wire        KEY2_N,        // 모드 (출발 / 픽업 / 픽업 취소)
    input  wire        CPU_HOLD,      // SW0 = 1 이면 RISC-V 만 리셋 (기여도 비교용)
    input  wire        SENSOR_RX,
    output wire        SENSOR_TX,
    output wire        UART_TXD,
    input  wire        UART_RXD,      // PC -> 보정값 (cal_rx)
    output reg  [17:0] LEDR,
    output wire [8:0]  LEDG,
    output wire [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);
    wire clk = CLOCK_50;

    reg rst_meta, rst_sync, hold_meta, hold_sync;
    always @(posedge clk) begin
        rst_meta  <= RESET_N;  rst_sync  <= rst_meta;
        hold_meta <= CPU_HOLD; hold_sync <= hold_meta;
    end
    wire reset     = !rst_sync;
    wire cpu_reset = reset | hold_sync;

    // ---------------- RISC-V CORE (Project 1 그대로) ----------------
    wire [31:0] pc, alu, wdata;
    wire        memwrite;
    reg  [31:0] instr, dmem_q;
    wire [31:0] rdata;

    CORE u_core (
        .CLK(clk), .RESET(cpu_reset), .INSTR(instr), .READDATA(rdata),
        .PC(pc), .MEMWRITE(memwrite), .ALURESULT(alu), .WRITEDATA(wdata));

    // IMEM/DMEM: 상승 에지에 바뀐 주소를 하강 에지에 읽음 (P1 비동기 메모리와 같은 타이밍)
    reg [31:0] imem [0:4095];
    reg [31:0] dmem [0:2047];
    initial begin
        $readmemh(PROGRAM_HEX, imem);
        $readmemh(DATA_HEX, dmem);
    end
    always @(negedge clk) instr <= imem[pc[13:2]];
    wire is_io = alu[31];
    always @(negedge clk) begin
        if (memwrite && !is_io) dmem[alu[12:2]] <= wdata;
        dmem_q <= dmem[alu[12:2]];
    end

    // ---------------- HuskyLens ----------------
    wire [15:0] h_seq, h_val;
    wire [3:0]  h_cnt;
    wire        h_err;
    wire [8:0]  io = alu[10:2];   // MMIO word 번호 (0xFFFFF800 -> 0)

    husky_poll #(.CLOCK_HZ(CLOCK_HZ), .BAUD_RATE(SENSOR_BAUD_RATE),
                 .POLL_CLKS(POLL_CLKS), .TIMEOUT_CLKS(TIMEOUT_CLKS)) u_husky (
        .clk(clk), .reset(reset), .rx(SENSOR_RX), .tx(SENSOR_TX),
        .seq(h_seq), .count(h_cnt), .err(h_err),
        .rd_blk(io[4:2]), .rd_fld(io[1:0]), .rd_val(h_val));

    // ---------------- PC 보정값 (판단 없음, 받은 값을 보여 줄 뿐) ----------------
    wire [7:0]  c_seq, c_hdr;
    wire [11:0] c_val;
    cal_rx #(.CLOCK_HZ(CLOCK_HZ), .BAUD_RATE(LOG_BAUD_RATE)) u_cal (
        .clk(clk), .reset(reset), .rx(UART_RXD), .seq(c_seq), .hdr(c_hdr), .rd_idx(io[4:0]), .rd_val(c_val));

    // ---------------- 버튼: 디바운스 후 누른 횟수 ----------------
    reg [1:0]  k_meta, k_sync, k_stable;
    reg [19:0] k_db [0:1];
    reg [7:0]  k_cnt [0:1];
    integer j;
    always @(posedge clk) begin
        k_meta <= {KEY2_N, KEY1_N};
        k_sync <= k_meta;
        if (reset) begin
            k_stable <= 2'b11;
            for (j = 0; j < 2; j = j + 1) begin k_db[j] <= 20'd0; k_cnt[j] <= 8'd0; end
        end else begin
            for (j = 0; j < 2; j = j + 1) begin
                if (k_sync[j] == k_stable[j]) k_db[j] <= 20'd0;
                else if (k_db[j] == DEBOUNCE_CLKS - 1) begin
                    k_db[j]     <= 20'd0;
                    k_stable[j] <= k_sync[j];
                    if (!k_sync[j]) k_cnt[j] <= k_cnt[j] + 8'd1;   // 눌림(1->0)
                end else k_db[j] <= k_db[j] + 20'd1;
            end
        end
    end

    reg [31:0] cycle;
    always @(posedge clk) cycle <= reset ? 32'd0 : cycle + 32'd1;

    wire [9:0] tx_cnt;

    reg [31:0] io_q;
    always @(*) begin
        io_q = 32'd0;
        case (io)
            9'd0: io_q = {16'd0, h_seq};
            9'd1: io_q = {28'd0, h_cnt};
            9'd2: io_q = {31'd0, h_err};
            9'd3: io_q = {24'd0, k_cnt[0]};
            9'd4: io_q = {24'd0, k_cnt[1]};
            9'd5: io_q = cycle;
            9'd6: io_q = {22'd0, tx_cnt};
            9'd7: io_q = {24'd0, c_seq};
            9'd8: io_q = {24'd0, c_hdr};
            default:
                if (io[8:5] == 4'b0010)      io_q = {16'd0, h_val};   // word 64..95
                else if (io[8:5] == 4'b0011) io_q = {20'd0, c_val};   // word 96..127
        endcase
    end
    assign rdata = is_io ? io_q : dmem_q;

    // ---------------- RISC-V 가 쓰는 출력 ----------------
    reg  [4:0] digit [0:7];
    reg  [8:1] ledg_sw;
    wire       io_wr = memwrite && is_io;
    integer k;
    always @(posedge clk) begin
        if (cpu_reset) begin
            for (k = 0; k < 8; k = k + 1) digit[k] <= 5'h10;
            LEDR    <= 18'd0;
            ledg_sw <= 8'd0;
        end else if (io_wr) begin
            if (io[8:3] == 6'b100000) digit[io[2:0]] <= wdata[4:0];  // word 256..263
            if (io == 9'd272) LEDR    <= wdata[17:0];
            if (io == 9'd273) ledg_sw <= wdata[8:1];
        end
    end

    tx_fifo #(.CLOCK_HZ(CLOCK_HZ), .BAUD_RATE(LOG_BAUD_RATE)) u_txf (
        .clk(clk), .reset(reset), .wr(io_wr && io == 9'd275), .din(wdata[7:0]),
        .count(tx_cnt), .tx(UART_TXD));

    assign LEDG = {ledg_sw, h_seq[0]};

    // 16 이상이면 꺼짐, 0..F 는 16진 글자 (DE2 HEX 는 active-low)
    function [6:0] seg;
        input [4:0] v;
        if (v[4]) seg = 7'h7F;
        else case (v[3:0])
            4'h0: seg = 7'h40;
            4'h1: seg = 7'h79; 4'h2: seg = 7'h24; 4'h3: seg = 7'h30; 4'h4: seg = 7'h19;
            4'h5: seg = 7'h12; 4'h6: seg = 7'h02; 4'h7: seg = 7'h78; 4'h8: seg = 7'h00;
            4'h9: seg = 7'h10; 4'hA: seg = 7'h08; 4'hB: seg = 7'h03; 4'hC: seg = 7'h46;
            4'hD: seg = 7'h21; 4'hE: seg = 7'h06; default: seg = 7'h0E;
        endcase
    endfunction
    assign HEX7 = seg(digit[0]); assign HEX6 = seg(digit[1]);
    assign HEX5 = seg(digit[2]); assign HEX4 = seg(digit[3]);
    assign HEX3 = seg(digit[4]); assign HEX2 = seg(digit[5]);
    assign HEX1 = seg(digit[6]); assign HEX0 = seg(digit[7]);
endmodule
