// uart_tx.v - 8N1 asynchronous UART transmitter (LSB first, idle HIGH)
module uart_tx #(
    parameter integer CLOCK_HZ     = 50000000,
    parameter integer BAUD_RATE    = 9600,
    parameter integer CLKS_PER_BIT = (CLOCK_HZ + (BAUD_RATE / 2)) / BAUD_RATE
) (
    input  wire       clk,
    input  wire       reset,
    input  wire       start,
    input  wire [7:0] data,
    output wire       tx,
    output reg        busy
);
    reg [9:0]  frame;
    reg [19:0] ticks;
    reg [3:0]  bit_idx;

    assign tx = frame[0];

    always @(posedge clk) begin
        if (reset) begin
            busy    <= 1'b0;
            frame   <= 10'h3ff;
            ticks   <= 20'd0;
            bit_idx <= 4'd0;
        end else if (!busy) begin
            frame   <= 10'h3ff;
            ticks   <= 20'd0;
            bit_idx <= 4'd0;
            if (start) begin
                busy  <= 1'b1;
                frame <= {1'b1, data, 1'b0}; // 8N1: stop(1), D7..D0, start(0)
            end
        end else begin
            if (ticks == CLKS_PER_BIT - 1) begin
                ticks <= 20'd0;
                if (bit_idx == 4'd9) begin
                    busy    <= 1'b0;
                    frame   <= 10'h3ff;
                    bit_idx <= 4'd0;
                end else begin
                    frame   <= {1'b1, frame[9:1]};
                    bit_idx <= bit_idx + 4'd1;
                end
            end else begin
                ticks <= ticks + 20'd1;
            end
        end
    end
endmodule

