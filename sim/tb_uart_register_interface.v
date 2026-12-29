`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 07:57:57 PM
// Design Name: 
// Module Name: tb_uart_register_interface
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

module tb_uart_register_interface;

    reg clk;
    reg reset;
    reg uart_rx_pin;

    wire uart_tx_pin;

    wire reg_wr_en;
    wire [7:0] reg_wr_addr;
    wire [15:0] reg_wr_data;

    wire [7:0] reg_rd_addr;
    reg [15:0] reg_rd_data;

    wire busy;

    localparam CLK_FREQ = 50000000;
    localparam BAUD_RATE = 115200;
    localparam BIT_TIME = 8680;

    integer errors;
    integer tests;

    reg [7:0] received_high;
    reg [7:0] received_low;

    uart_register_interface #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) uut (
        .clk(clk),
        .reset(reset),
        .uart_rx_pin(uart_rx_pin),
        .uart_tx_pin(uart_tx_pin),
        .reg_wr_en(reg_wr_en),
        .reg_wr_addr(reg_wr_addr),
        .reg_wr_data(reg_wr_data),
        .reg_rd_addr(reg_rd_addr),
        .reg_rd_data(reg_rd_data),
        .busy(busy)
    );

    always #10 clk = ~clk;

    task send_uart_byte;
        input [7:0] data;
        integer i;
        begin
            uart_rx_pin = 1'b0;
            #(BIT_TIME);

            for (i = 0; i < 8; i = i + 1) begin
                uart_rx_pin = data[i];
                #(BIT_TIME);
            end

            uart_rx_pin = 1'b1;
            #(BIT_TIME);
            #(BIT_TIME);
        end
    endtask

task receive_uart_byte;
    output [7:0] data;
    integer i;
    begin
        @(negedge uart_tx_pin);

        // Sample at the center of the first data bit.
        #(BIT_TIME + BIT_TIME/2);

        for (i = 0; i < 8; i = i + 1) begin
            data[i] = uart_tx_pin;
            #(BIT_TIME);
        end

        // Check the stop bit at its center.
        if (uart_tx_pin !== 1'b1)
            $display("WARNING: UART stop bit error");

        // No additional bit-period delay here.
    end
endtask

   
    task check;
        input condition;
        input [8*80-1:0] message;
        begin
            tests = tests + 1;
            if (condition) begin
                $display("PASS: %0s", message);
            end
            else begin
                errors = errors + 1;
                $display("FAIL: %0s", message);
            end
        end
    endtask

    initial begin
        clk = 0;
        reset = 1;
        uart_rx_pin = 1;
        reg_rd_data = 16'h0000;
        errors = 0;
        tests = 0;

        repeat (10) @(posedge clk);
        reset = 0;
        repeat (10) @(posedge clk);

        // WRITE: A5 01 02 12 34
        fork
            begin
                send_uart_byte(8'hA5);
                send_uart_byte(8'h01);
                send_uart_byte(8'h02);
                send_uart_byte(8'h12);
                send_uart_byte(8'h34);
            end
            begin
                wait(reg_wr_en == 1'b1);
                check(reg_wr_addr == 8'h02,
                      "UART write register address");
                check(reg_wr_data == 16'h1234,
                      "UART write register data");
            end
        join

        repeat (20) @(posedge clk);

        // READ: A5 02 14
        // Expected response: 56 78
        reg_rd_data = 16'h5678;

        fork
            begin
                send_uart_byte(8'hA5);
                send_uart_byte(8'h02);
                send_uart_byte(8'h14);
            end
            begin
                wait(reg_rd_addr == 8'h14);
                receive_uart_byte(received_high);
                receive_uart_byte(received_low);

                check(received_high == 8'h56,
                      "UART read response high byte");
                check(received_low == 8'h78,
                      "UART read response low byte");
            end
        join

        repeat (20) @(posedge clk);

        $display("--------------------------------");
        $display("UART REGISTER INTERFACE RESULTS");
        $display("TOTAL TESTS = %0d", tests);
        $display("ERRORS      = %0d", errors);

        if (errors == 0)
            $display("UART REGISTER INTERFACE TEST PASS");
        else
            $display("UART REGISTER INTERFACE TEST FAIL");

        $display("--------------------------------");

        $finish;
    end

    initial begin
        #200000000;
        $display("ERROR: TESTBENCH TIMEOUT");
        $finish;
    end

endmodule
