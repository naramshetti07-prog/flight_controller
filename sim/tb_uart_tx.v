`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 05:25:50 PM
// Design Name: 
// Module Name: tb_uart_tx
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

module tb_uart_tx;

    reg clk;
    reg reset;
    reg start;
    reg [7:0] data_in;

    wire tx;
    wire busy;
    wire done;

    uart_tx #(
        .CLK_FREQ(1000000),
        .BAUD_RATE(10000)
    ) uut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .data_in(data_in),
        .tx(tx),
        .busy(busy),
        .done(done)
    );

    // 1 MHz clock: 1 us period
    initial begin
        clk = 0;
        forever #500 clk = ~clk;
    end

    initial begin

        $monitor(
            "Time=%0t | Data=%h | TX=%b | Busy=%b | Done=%b",
            $time, data_in, tx, busy, done
        );

        reset = 1;
        start = 0;
        data_in = 8'h00;

        #2000;
        reset = 0;

        // Transmit test byte A5
        @(negedge clk);
        data_in = 8'hA5;
        start = 1;

        @(negedge clk);
        start = 0;

        // Wait for complete UART frame
        wait(done == 1);

        #2000;

        $finish;

    end

endmodule
