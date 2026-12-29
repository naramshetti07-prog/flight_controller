`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 07:50:05 PM
// Design Name: 
// Module Name: uart_register_interface
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////



`timescale 1ns / 1ps

module uart_register_interface #(
    parameter CLK_FREQ = 50000000,
    parameter BAUD_RATE = 115200
)(
    input wire clk,
    input wire reset,

    input wire uart_rx_pin,
    output wire uart_tx_pin,

    output reg reg_wr_en,
    output reg [7:0] reg_wr_addr,
    output reg [15:0] reg_wr_data,

    output reg [7:0] reg_rd_addr,
    input wire [15:0] reg_rd_data,

    output wire busy
);

    localparam WAIT_SYNC   = 4'd0;
    localparam GET_CMD     = 4'd1;
    localparam GET_ADDR    = 4'd2;
    localparam GET_DATA_H  = 4'd3;
    localparam GET_DATA_L  = 4'd4;
    localparam READ_WAIT   = 4'd5;
    localparam TX_HIGH     = 4'd6;
    localparam WAIT_HIGH   = 4'd7;
    localparam TX_LOW      = 4'd8;
    localparam WAIT_LOW    = 4'd9;

    localparam CMD_WRITE = 8'h01;
    localparam CMD_READ  = 8'h02;
    localparam SYNC_BYTE = 8'hA5;

    reg [3:0] state;
    reg [7:0] command;
    reg [7:0] data_high;
    reg [15:0] read_latch;

    wire [7:0] rx_data;
    wire rx_valid;
    wire rx_busy;

    reg tx_start;
    reg [7:0] tx_data;
    wire tx_busy;
    wire tx_done;

    uart_rx #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) uart_receiver (
        .clk(clk),
        .reset(reset),
        .rx(uart_rx_pin),
        .data_out(rx_data),
        .data_valid(rx_valid),
        .busy(rx_busy)
    );

    uart_tx #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) uart_transmitter (
        .clk(clk),
        .reset(reset),
        .start(tx_start),
        .data_in(tx_data),
        .tx(uart_tx_pin),
        .busy(tx_busy),
        .done(tx_done)
    );

    assign busy = (state != WAIT_SYNC) || rx_busy || tx_busy;

    always @(posedge clk) begin
        if (reset) begin
            state       <= WAIT_SYNC;
            command     <= 8'd0;
            data_high   <= 8'd0;
            read_latch  <= 16'd0;

            reg_wr_en   <= 1'b0;
            reg_wr_addr <= 8'd0;
            reg_wr_data <= 16'd0;
            reg_rd_addr <= 8'd0;

            tx_start    <= 1'b0;
            tx_data     <= 8'd0;
        end
        else begin
            // Default: write and transmit-start are one-cycle pulses.
            reg_wr_en <= 1'b0;
            tx_start  <= 1'b0;

            case (state)

                WAIT_SYNC: begin
                    if (rx_valid && rx_data == SYNC_BYTE)
                        state <= GET_CMD;
                end

                GET_CMD: begin
                    if (rx_valid) begin
                        if ((rx_data == CMD_WRITE) ||
                            (rx_data == CMD_READ)) begin
                            command <= rx_data;
                            state <= GET_ADDR;
                        end
                        else begin
                            state <= WAIT_SYNC;
                        end
                    end
                end

                GET_ADDR: begin
                    if (rx_valid) begin
                        reg_rd_addr <= rx_data;
                        reg_wr_addr <= rx_data;

                        if (command == CMD_WRITE)
                            state <= GET_DATA_H;
                        else
                            state <= READ_WAIT;
                    end
                end

                GET_DATA_H: begin
                    if (rx_valid) begin
                        data_high <= rx_data;
                        state <= GET_DATA_L;
                    end
                end

                GET_DATA_L: begin
                    if (rx_valid) begin
                        reg_wr_data <= {data_high, rx_data};
                        reg_wr_en <= 1'b1;
                        state <= WAIT_SYNC;
                    end
                end

                READ_WAIT: begin
                    // Allow the register-bank read mux to settle.
                    read_latch <= reg_rd_data;
                    state <= TX_HIGH;
                end

                TX_HIGH: begin
                    if (!tx_busy) begin
                        tx_data <= read_latch[15:8];
                        tx_start <= 1'b1;
                        state <= WAIT_HIGH;
                    end
                end

                WAIT_HIGH: begin
                    if (tx_done)
                        state <= TX_LOW;
                end

                TX_LOW: begin
                    if (!tx_busy) begin
                        tx_data <= read_latch[7:0];
                        tx_start <= 1'b1;
                        state <= WAIT_LOW;
                    end
                end

                WAIT_LOW: begin
                    if (tx_done)
                        state <= WAIT_SYNC;
                end

                default: begin
                    state <= WAIT_SYNC;
                end

            endcase
        end
    end

endmodule

