`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 03:59:50 PM
// Design Name: 
// Module Name: tb_altitude_controller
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

module tb_altitude_controller;

reg clk;
    reg reset;
    reg enable;

reg signed [15:0] target_altitude;
    reg signed [15:0] measured_altitude;

reg signed [7:0] kp;
    reg signed [7:0] ki;
    reg signed [7:0] kd;

    wire signed [15:0] altitude_output;

altitude_controller uut (
        .clk(clk),
        .reset(reset),
        .enable(enable),

.target_altitude(target_altitude),
        .measured_altitude(measured_altitude),

.kp(kp),
        .ki(ki),
        .kd(kd),

.altitude_output(altitude_output)
    );

// 50 MHz clock
    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    initial begin

$monitor(
            "Time=%0t | Target Altitude=%d | Measured Altitude=%d | Output=%d",
            $time,
            target_altitude,
            measured_altitude,
            altitude_output
        );

reset = 1;
        enable = 0;

target_altitude = 16'sd100;
        measured_altitude = 16'sd0;

kp = 8'sd2;
        ki = 8'sd0;
        kd = 8'sd0;

#25;
        reset = 0;
        enable = 1;

// Test 1: Drone below target altitude
        repeat (3)
            @(posedge clk);

// Test 2: Drone approaches target altitude
        @(negedge clk);
        measured_altitude = 16'sd50;

repeat (3)
            @(posedge clk);

// Test 3: Drone reaches target altitude
        @(negedge clk);
        measured_altitude = 16'sd100;

repeat (3)
            @(posedge clk);

// Test 4: Drone rises above target altitude
        @(negedge clk);
        measured_altitude = 16'sd120;

repeat (3)
            @(posedge clk);

@(negedge clk);
        enable = 0;

#30;
        $finish;

    end

endmodule
