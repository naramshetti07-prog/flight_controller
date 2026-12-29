`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 05:14:40 PM
// Design Name: 
// Module Name: tb_watchdog_timer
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

module tb_watchdog_timer;

    reg clk;
    reg reset;
    reg enable;
    reg heartbeat;

    wire watchdog_expired;
    wire system_reset_request;

    watchdog_timer #(
        .TIMEOUT_CYCLES(20)
    ) uut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .heartbeat(heartbeat),
        .watchdog_expired(watchdog_expired),
        .system_reset_request(system_reset_request)
    );

    // 50 MHz clock
    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    // Heartbeat generator
    initial begin
        heartbeat = 0;

        wait (reset == 0);
        wait (enable == 1);

        // Send periodic heartbeats
        repeat (5) begin
            repeat (10) @(negedge clk);
            heartbeat = 1;
            @(negedge clk);
            heartbeat = 0;
        end

        // Stop heartbeat to test timeout
        heartbeat = 0;
    end

    initial begin

        $monitor(
            "Time=%0t | Heartbeat=%b | Counter=%d | Expired=%b | ResetRequest=%b",
            $time,
            heartbeat,
            uut.counter,
            watchdog_expired,
            system_reset_request
        );

        reset = 1;
        enable = 0;

        #40;
        reset = 0;
        enable = 1;

        // Allow heartbeat generator to operate
        repeat (65) @(negedge clk);

        // Wait for timeout after heartbeat stops
        repeat (25) @(negedge clk);

        // Verify timeout remains asserted
        repeat (5) @(negedge clk);

        // Reset watchdog
        reset = 1;
        #20;
        reset = 0;

        #40;
        $finish;

    end

endmodule

