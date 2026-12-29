`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 06:49:20 PM
// Design Name: 
// Module Name: tb_spi_master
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

module tb_spi_master;

    reg clk;
    reg reset;
    reg start;

    reg [7:0] tx_data;
    reg miso;

    wire [7:0] rx_data;
    wire mosi;
    wire sclk;
    wire cs_n;
    wire busy;
    wire done;

    reg [7:0] slave_shift;

    // SPI master
    spi_master #(
        .CLK_DIV(4)
    ) uut (
        .clk(clk),
        .reset(reset),
        .start(start),

        .tx_data(tx_data),
        .miso(miso),

        .rx_data(rx_data),
        .mosi(mosi),
        .sclk(sclk),
        .cs_n(cs_n),
        .busy(busy),
        .done(done)
    );

    // 100 MHz simulation clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Simulated SPI slave
    initial begin
        miso = 0;
        slave_shift = 8'h3C;
    end

    // Load first slave bit when selected
    always @(negedge cs_n) begin
        slave_shift = 8'h3C;
        miso = slave_shift[7];
    end

    // Mode 0: update slave data on falling SCLK
    always @(negedge sclk) begin
        if (!cs_n) begin
            slave_shift = {
                slave_shift[6:0], 1'b0
            };

            miso = slave_shift[7];
        end
    end

    initial begin

        $monitor(
            "Time=%0t | TX=%h | RX=%h | MOSI=%b | MISO=%b | SCLK=%b | CS=%b | BUSY=%b | DONE=%b",
            $time, tx_data, rx_data,
            mosi, miso, sclk, cs_n, busy, done
        );

        reset = 1;
        start = 0;
        tx_data = 8'h00;

        #30;
        reset = 0;

        @(negedge clk);
        tx_data = 8'hA5;
        start = 1;

        @(negedge clk);
        start = 0;

        wait(done == 1'b1);

        #20;

        if (rx_data == 8'h3C)
            $display("SPI LOOPBACK PASS: Received 3C");
        else
            $display("SPI LOOPBACK FAIL: Received %h",
                     rx_data);

        #50;
        $finish;

    end

endmodule
