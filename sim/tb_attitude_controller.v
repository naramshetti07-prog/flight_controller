`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 03:54:15 PM
// Design Name: 
// Module Name: tb_attitude_controller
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

module tb_attitude_controller;

    reg clk;
    reg reset;
    reg enable;

    reg signed [15:0] roll_setpoint;
    reg signed [15:0] pitch_setpoint;
    reg signed [15:0] yaw_setpoint;

    reg signed [15:0] roll_measured;
    reg signed [15:0] pitch_measured;
    reg signed [15:0] yaw_measured;

    reg signed [7:0] kp_roll, ki_roll, kd_roll;
    reg signed [7:0] kp_pitch, ki_pitch, kd_pitch;
    reg signed [7:0] kp_yaw, ki_yaw, kd_yaw;

    wire signed [15:0] roll_output;
    wire signed [15:0] pitch_output;
    wire signed [15:0] yaw_output;

    attitude_controller uut (
        .clk(clk),
        .reset(reset),
        .enable(enable),

        .roll_setpoint(roll_setpoint),
        .pitch_setpoint(pitch_setpoint),
        .yaw_setpoint(yaw_setpoint),

        .roll_measured(roll_measured),
        .pitch_measured(pitch_measured),
        .yaw_measured(yaw_measured),

        .kp_roll(kp_roll), .ki_roll(ki_roll),
        .kd_roll(kd_roll),

        .kp_pitch(kp_pitch), .ki_pitch(ki_pitch),
        .kd_pitch(kd_pitch),

        .kp_yaw(kp_yaw), .ki_yaw(ki_yaw),
        .kd_yaw(kd_yaw),

        .roll_output(roll_output),
        .pitch_output(pitch_output),
        .yaw_output(yaw_output)
    );

    // 50 MHz clock
    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    initial begin

        $monitor(
            "Time=%0t | Roll=%d | Pitch=%d | Yaw=%d",
            $time, roll_output, pitch_output, yaw_output
        );

        reset = 1;
        enable = 0;

        roll_setpoint = 16'sd10;
        pitch_setpoint = 16'sd20;
        yaw_setpoint = 16'sd30;

        roll_measured = 16'sd0;
        pitch_measured = 16'sd0;
        yaw_measured = 16'sd0;

        kp_roll = 8'sd2;
        ki_roll = 8'sd0;
        kd_roll = 8'sd0;

        kp_pitch = 8'sd2;
        ki_pitch = 8'sd0;
        kd_pitch = 8'sd0;

        kp_yaw = 8'sd2;
        ki_yaw = 8'sd0;
        kd_yaw = 8'sd0;

        #25;
        reset = 0;
        enable = 1;

        repeat (4)
            @(posedge clk);

        @(negedge clk);
        roll_measured = 16'sd5;
        pitch_measured = 16'sd10;
        yaw_measured = 16'sd15;

        repeat (4)
            @(posedge clk);

        @(negedge clk);
        enable = 0;

        #30;
        $finish;

    end

endmodule

