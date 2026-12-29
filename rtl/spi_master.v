`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 06:48:05 PM
// Design Name: 
// Module Name: spi_master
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




module spi_master #(
    parameter CLK_DIV = 4
)(
    input clk,
    input reset,
    input start,

    input [7:0] tx_data,
    input miso,

    output reg [7:0] rx_data,
    output reg mosi,
    output reg sclk,
    output reg cs_n,
    output reg busy,
    output reg done
);

    localparam IDLE = 1'b0;
    localparam TRANSFER = 1'b1;

    reg state;

    reg [31:0] clk_count;
    reg [2:0] bit_count;

    reg [7:0] tx_shift;
    reg [7:0] rx_shift;

    always @(posedge clk) begin

        if (reset) begin
            state <= IDLE;
            clk_count <= 0;
            bit_count <= 0;

            tx_shift <= 0;
            rx_shift <= 0;
            rx_data <= 0;

            mosi <= 0;
            sclk <= 0;
            cs_n <= 1;

            busy <= 0;
            done <= 0;
        end

        else begin

            done <= 0;

            case (state)

                IDLE: begin
                    sclk <= 0;
                    cs_n <= 1;
                    busy <= 0;
                    clk_count <= 0;

                    if (start) begin
                        tx_shift <= tx_data;
                        rx_shift <= 0;

                        bit_count <= 0;

                        mosi <= tx_data[7];
                        cs_n <= 0;
                        busy <= 1;

                        state <= TRANSFER;
                    end
                end

                TRANSFER: begin

                    if (clk_count == CLK_DIV - 1) begin

                        clk_count <= 0;

                        // Rising edge: sample MISO
                        if (sclk == 0) begin

                            sclk <= 1;
                            rx_shift <= {
                                rx_shift[6:0], miso
                            };

                        end

                        // Falling edge: change MOSI
                        else begin

                            sclk <= 0;

                            if (bit_count == 3'd7) begin

                                rx_data <= rx_shift;
                                cs_n <= 1;
                                busy <= 0;
                                done <= 1;

                                state <= IDLE;

                            end

                            else begin

                                bit_count <= bit_count + 1'b1;

                                tx_shift <= {
                                    tx_shift[6:0], 1'b0
                                };

                                mosi <= tx_shift[6];

                            end

                        end

                    end

                    else begin
                        clk_count <= clk_count + 1'b1;
                    end

                end

                default: begin
                    state <= IDLE;
                    sclk <= 0;
                    cs_n <= 1;
                    busy <= 0;
                end

            endcase

        end
    end

endmodule
