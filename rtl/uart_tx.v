`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 05:24:08 PM
// Design Name: 
// Module Name: uart_tx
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



module uart_tx #(
    parameter CLK_FREQ = 50000000,
    parameter BAUD_RATE = 115200
)(
    input clk,
    input reset,
    input start,
    input [7:0] data_in,

    output reg tx,
    output reg busy,
    output reg done
);

    localparam CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    localparam IDLE  = 2'd0;
    localparam START = 2'd1;
    localparam DATA  = 2'd2;
    localparam STOP  = 2'd3;

    reg [1:0] state;
    reg [31:0] baud_counter;
    reg [2:0] bit_index;
    reg [7:0] data_buffer;

    always @(posedge clk) begin

        if (reset) begin
            state        <= IDLE;
            baud_counter <= 0;
            bit_index    <= 0;
            data_buffer  <= 0;
            tx           <= 1'b1;
            busy         <= 1'b0;
            done         <= 1'b0;
        end

        else begin

            done <= 1'b0;

            case (state)

                IDLE: begin
                    tx <= 1'b1;
                    busy <= 1'b0;
                    baud_counter <= 0;
                    bit_index <= 0;

                    if (start) begin
                        data_buffer <= data_in;
                        tx <= 1'b0;
                        busy <= 1'b1;
                        state <= START;
                    end
                end

                START: begin
                    if (baud_counter == CLKS_PER_BIT - 1) begin
                        baud_counter <= 0;
                        tx <= data_buffer[0];
                        data_buffer <= data_buffer >> 1;
                        bit_index <= 0;
                        state <= DATA;
                    end
                    else begin
                        baud_counter <= baud_counter + 1'b1;
                    end
                end

                DATA: begin
                    if (baud_counter == CLKS_PER_BIT - 1) begin
                        baud_counter <= 0;

                        if (bit_index == 3'd7) begin
                            tx <= 1'b1;
                            state <= STOP;
                        end
                        else begin
                            tx <= data_buffer[0];
                            data_buffer <= data_buffer >> 1;
                            bit_index <= bit_index + 1'b1;
                        end
                    end
                    else begin
                        baud_counter <= baud_counter + 1'b1;
                    end
                end

                STOP: begin
                    if (baud_counter == CLKS_PER_BIT - 1) begin
                        baud_counter <= 0;
                        tx <= 1'b1;
                        busy <= 1'b0;
                        done <= 1'b1;
                        state <= IDLE;
                    end
                    else begin
                        baud_counter <= baud_counter + 1'b1;
                    end
                end

                default: begin
                    state <= IDLE;
                    tx <= 1'b1;
                    busy <= 1'b0;
                    baud_counter <= 0;
                end

            endcase
        end
    end

endmodule

