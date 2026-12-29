`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 04:16:27 PM
// Design Name: 
// Module Name: tb_quad_mixer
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

module tb_quad_mixer;

    reg [15:0] throttle;

    reg signed [15:0] roll_correction;
    reg signed [15:0] pitch_correction;
    reg signed [15:0] yaw_correction;

    wire [15:0] motor1;
    wire [15:0] motor2;
    wire [15:0] motor3;
    wire [15:0] motor4;

    quad_mixerv uut (
        .throttle(throttle),
        .roll_correction(roll_correction),
        .pitch_correction(pitch_correction),
        .yaw_correction(yaw_correction),

        .motor1(motor1),
        .motor2(motor2),
        .motor3(motor3),
        .motor4(motor4)
    );

    initial begin

        $monitor(
            "Time=%0t | Throttle=%d | M1=%d | M2=%d | M3=%d | M4=%d",
            $time, throttle, motor1, motor2, motor3, motor4
        );

        // Test 1: Equal throttle, no correction
        throttle = 16'd30000;
        roll_correction = 16'sd0;
        pitch_correction = 16'sd0;
        yaw_correction = 16'sd0;

        #20;

        // Test 2: All three corrections
        throttle = 16'd30000;
        roll_correction = 16'sd1000;
        pitch_correction = 16'sd2000;
        yaw_correction = 16'sd500;

        #20;

        // Test 3: Negative corrections
        roll_correction = -16'sd1000;
        pitch_correction = -16'sd2000;
        yaw_correction = -16'sd500;

        #20;

        // Test 4: Upper saturation
        throttle = 16'd65000;
        roll_correction = 16'sd10000;
        pitch_correction = 16'sd0;
        yaw_correction = 16'sd0;

        #20;

        // Test 5: Lower saturation
        throttle = 16'd1000;
        roll_correction = -16'sd5000;
        pitch_correction = 16'sd0;
        yaw_correction = 16'sd0;

        #20;

        $finish;

    end

endmodule

