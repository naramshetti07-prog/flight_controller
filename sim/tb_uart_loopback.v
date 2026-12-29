`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 06:40:51 PM
// Design Name: 
// Module Name: tb_uart_loopback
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

module tb_uart_loopback;

    reg clk;
    reg reset;
    reg start;
    reg [7:0] data_in;

    wire tx;
    wire tx_busy;
    wire tx_done;

    wire [7:0] received_data;
    wire rx_valid;
    wire rx_busy;

    uart_tx #(
        .CLK_FREQ(1000000),
        .BAUD_RATE(10000)
    ) transmitter (
        .clk(clk),
        .reset(reset),
        .start(start),
        .data_in(data_in),
        .tx(tx),
        .busy(tx_busy),
        .done(tx_done)
    );

    uart_rx #(
        .CLK_FREQ(1000000),
        .BAUD_RATE(10000)
    ) receiver (
        .clk(clk),
        .reset(reset),
        .rx(tx),
        .data_out(received_data),
        .data_valid(rx_valid),
        .busy(rx_busy)
    );

    // 1 MHz clock
    initial begin
        clk = 0;
        forever #500 clk = ~clk;
    end

    initial begin

        reset = 1;
        start = 0;
        data_in = 8'h00;

        #3000;
        reset = 0;

        // Transmit byte A5
        @(negedge clk);
        data_in = 8'hA5;
        start = 1;

        @(negedge clk);
        start = 0;

        // Wait for receiver to finish
        wait(rx_valid == 1'b1);

        if (received_data == 8'hA5)
            $display("UART LOOPBACK PASS: Received A5");
        else
            $display("UART LOOPBACK FAIL: Received %h",
                     received_data);

        #1000;
        $finish;

    end

endmodule
