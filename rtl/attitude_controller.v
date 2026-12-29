`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 03:52:06 PM
// Design Name: 
// Module Name: attitude_controller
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



module attitude_controller (
    input clk,
    input reset,
    input enable,

    // Desired attitude
    input signed [15:0] roll_setpoint,
    input signed [15:0] pitch_setpoint,
    input signed [15:0] yaw_setpoint,

    // Measured attitude
    input signed [15:0] roll_measured,
    input signed [15:0] pitch_measured,
    input signed [15:0] yaw_measured,

    // Roll PID gains
    input signed [7:0] kp_roll,
    input signed [7:0] ki_roll,
    input signed [7:0] kd_roll,

    // Pitch PID gains
    input signed [7:0] kp_pitch,
    input signed [7:0] ki_pitch,
    input signed [7:0] kd_pitch,

    // Yaw PID gains
    input signed [7:0] kp_yaw,
    input signed [7:0] ki_yaw,
    input signed [7:0] kd_yaw,

    // Controller outputs
    output signed [15:0] roll_output,
    output signed [15:0] pitch_output,
    output signed [15:0] yaw_output
);

    pid_controller roll_pid (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .setpoint(roll_setpoint),
        .measured_value(roll_measured),
        .kp(kp_roll),
        .ki(ki_roll),
        .kd(kd_roll),
        .control_output(roll_output)
    );

    pid_controller pitch_pid (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .setpoint(pitch_setpoint),
        .measured_value(pitch_measured),
        .kp(kp_pitch),
        .ki(ki_pitch),
        .kd(kd_pitch),
        .control_output(pitch_output)
    );

    pid_controller yaw_pid (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .setpoint(yaw_setpoint),
        .measured_value(yaw_measured),
        .kp(kp_yaw),
        .ki(ki_yaw),
        .kd(kd_yaw),
        .control_output(yaw_output)
    );

endmodule

