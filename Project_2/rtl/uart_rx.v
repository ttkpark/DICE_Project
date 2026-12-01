// uart_rx.v - 8N1 asynchronous UART receiver (2-FF sync, half-bit start confirm, bit-center sample)
module uart_rx #(
    parameter integer CLOCK_HZ     = 50000000,
    parameter integer BAUD_RATE    = 9600,
    parameter integer CLKS_PER_BIT = (CLOCK_HZ + (BAUD_RATE / 2)) / BAUD_RATE
) (
    input  wire       clk,
    input  wire       reset,
    input  wire       rx,
    output reg  [7:0] data,
    output reg        valid,
    output reg        frame_err
);
    localparam integer HALF_BIT = (CLKS_PER_BIT / 2);

    localparam [2:0] ST_IDLE      = 3'd0;
    localparam [2:0] ST_START     = 3'd1;
    localparam [2:0] ST_DATA      = 3'd2;
    localparam [2:0] ST_STOP      = 3'd3;
    localparam [2:0] ST_WAIT_HIGH = 3'd4;

    reg        rx_meta;
    reg        rx_sync;
    reg [2:0]  state;
    reg [19:0] ticks;
    reg [2:0]  bit_idx;
    reg [7:0]  shift_reg;

    // Two-stage input synchronizer
    always @(posedge clk) begin
        if (reset) begin
            rx_meta <= 1'b1;
            rx_sync <= 1'b1;
        end else begin
            rx_meta <= rx;
            rx_sync <= rx_meta;
        end
    end

    always @(posedge clk) begin
        if (reset) begin
            state     <= ST_IDLE;
            ticks     <= 20'd0;
            bit_idx   <= 3'd0;
            shift_reg <= 8'h00;
            data      <= 8'h00;
            valid     <= 1'b0;
            frame_err <= 1'b0;
        end else begin
            valid     <= 1'b0;
            frame_err <= 1'b0;

            case (state)
                ST_IDLE: begin
                    ticks   <= 20'd0;
                    bit_idx <= 3'd0;
                    if (rx_sync == 1'b0) begin
                        state <= ST_START;
                    end
                end

                ST_START: begin
                    if (ticks == HALF_BIT - 1) begin
                        ticks <= 20'd0;
                        if (rx_sync == 1'b0) begin
                            state <= ST_DATA;
                        end else begin
                            state <= ST_IDLE; // false start glitch
                        end
                    end else begin
                        ticks <= ticks + 20'd1;
                    end
                end

                ST_DATA: begin
                    if (ticks == CLKS_PER_BIT - 1) begin
                        ticks     <= 20'd0;
                        shift_reg <= {rx_sync, shift_reg[7:1]};
                        if (bit_idx == 3'd7) begin
                            state <= ST_STOP;
                        end else begin
                            bit_idx <= bit_idx + 3'd1;
                        end
                    end else begin
                        ticks <= ticks + 20'd1;
                    end
                end

                ST_STOP: begin
                    if (ticks == CLKS_PER_BIT - 1) begin
                        ticks <= 20'd0;
                        if (rx_sync == 1'b1) begin
                            data  <= shift_reg;
                            valid <= 1'b1;
                            state <= ST_IDLE;
                        end else begin
                            frame_err <= 1'b1;
                            state     <= ST_WAIT_HIGH;
                        end
                    end else begin
                        ticks <= ticks + 20'd1;
                    end
                end

                ST_WAIT_HIGH: begin
                    if (rx_sync == 1'b1) begin
                        state <= ST_IDLE;
                    end
                end

                default: state <= ST_IDLE;
            endcase
        end
    end
endmodule

