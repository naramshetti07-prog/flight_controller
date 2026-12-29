`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 06:39:47 PM
// Design Name: 
// Module Name: uart_rx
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



module uart_rx #(
    parameter CLK_FREQ = 50000000,
    parameter BAUD_RATE = 115200
)(
    input clk,
    input reset,
    input rx,

    output reg [7:0] data_out,
    output reg data_valid,
    output reg busy
);

    localparam CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    localparam IDLE  = 2'd0;
    localparam START = 2'd1;
    localparam DATA  = 2'd2;
    localparam STOP  = 2'd3;

    reg [1:0] state;
    reg [31:0] baud_counter;
    reg [2:0] bit_index;
    reg [7:0] rx_buffer;

    reg rx_sync1;
    reg rx_sync2;

    // Synchronize asynchronous serial input
    always @(posedge clk) begin
        if (reset) begin
            rx_sync1 <= 1'b1;
            rx_sync2 <= 1'b1;
        end
        else begin
            rx_sync1 <= rx;
            rx_sync2 <= rx_sync1;
        end
    end

    always @(posedge clk) begin

        if (reset) begin
            state <= IDLE;
            baud_counter <= 0;
            bit_index <= 0;
            rx_buffer <= 0;
            data_out <= 0;
            data_valid <= 0;
            busy <= 0;
        end

        else begin

            data_valid <= 1'b0;

            case (state)

                IDLE: begin
                    baud_counter <= 0;
                    bit_index <= 0;
                    busy <= 0;

                    if (rx_sync2 == 1'b0) begin
                        state <= START;
                        busy <= 1;
                    end
                end

                START: begin
                    if (baud_counter == (CLKS_PER_BIT / 2) - 1) begin
                        baud_counter <= 0;

                        if (rx_sync2 == 1'b0)
                            state <= DATA;
                        else begin
                            state <= IDLE;
                            busy <= 0;
                        end
                    end
                    else begin
                        baud_counter <= baud_counter + 1'b1;
                    end
                end

                DATA: begin
                    if (baud_counter == CLKS_PER_BIT - 1) begin
                        baud_counter <= 0;
                        rx_buffer[bit_index] <= rx_sync2;

                        if (bit_index == 3'd7)
                            state <= STOP;
                        else
                            bit_index <= bit_index + 1'b1;
                    end
                    else begin
                        baud_counter <= baud_counter + 1'b1;
                    end
                end

                STOP: begin
                    if (baud_counter == CLKS_PER_BIT - 1) begin
                        baud_counter <= 0;
                        data_out <= rx_buffer;
                        data_valid <= 1'b1;
                        busy <= 0;
                        state <= IDLE;
                    end
                    else begin
                        baud_counter <= baud_counter + 1'b1;
                    end
                end

                default: begin
                    state <= IDLE;
                    baud_counter <= 0;
                    busy <= 0;
                end

            endcase
        end
    end

endmodule
