`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 11:14:16 PM
// Design Name: 
// Module Name: sensor_chain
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

module sensor_chain (
    input wire clk,
    input wire reset,

    // Sensor validity
    input wire sensor_valid,

    // Raw IMU inputs
    input wire signed [15:0] gyro_x,
    input wire signed [15:0] gyro_y,
    input wire signed [15:0] gyro_z,

    input wire signed [15:0] accel_x,
    input wire signed [15:0] accel_y,
    input wire signed [15:0] accel_z,

    // Other sensor inputs
    input wire [15:0] altitude_measured,
    input wire [15:0] lidar_front,

    // Fused attitude outputs
    output wire signed [15:0] roll_estimate,
    output wire signed [15:0] pitch_estimate,
    output wire signed [15:0] yaw_estimate,

    // Captured sensor outputs
    output wire signed [15:0] gyro_x_out,
    output wire signed [15:0] gyro_y_out,
    output wire signed [15:0] gyro_z_out,

    output wire signed [15:0] accel_x_out,
    output wire signed [15:0] accel_y_out,
    output wire signed [15:0] accel_z_out,

    output wire signed [15:0] roll_out,
    output wire signed [15:0] pitch_out,
    output wire signed [15:0] yaw_out,

    output wire [15:0] altitude_out,
    output wire [15:0] lidar_out,

    output wire fusion_valid,
    output wire data_ready,
    output wire sensor_fault
);

    // Sensor fusion block
    sensor_fusion fusion_unit (
        .clk(clk),
        .reset(reset),
        .sensor_valid(sensor_valid),

        .gyro_x(gyro_x),
        .gyro_y(gyro_y),
        .gyro_z(gyro_z),

        .accel_x(accel_x),
        .accel_y(accel_y),

        .roll_estimate(roll_estimate),
        .pitch_estimate(pitch_estimate),
        .yaw_estimate(yaw_estimate),

        .fusion_valid(fusion_valid)
    );

    // Sensor interface block
    sensor_interface interface_unit (
        .clk(clk),
        .reset(reset),

        .sensor_valid(sensor_valid),
        .fusion_valid(fusion_valid),

        .gyro_x(gyro_x),
        .gyro_y(gyro_y),
        .gyro_z(gyro_z),

        .accel_x(accel_x),
        .accel_y(accel_y),
        .accel_z(accel_z),

        .roll_estimate(roll_estimate),
        .pitch_estimate(pitch_estimate),
        .yaw_estimate(yaw_estimate),

        .altitude_measured(altitude_measured),
        .lidar_front(lidar_front),

        .gyro_x_out(gyro_x_out),
        .gyro_y_out(gyro_y_out),
        .gyro_z_out(gyro_z_out),

        .accel_x_out(accel_x_out),
        .accel_y_out(accel_y_out),
        .accel_z_out(accel_z_out),

        .roll_out(roll_out),
        .pitch_out(pitch_out),
        .yaw_out(yaw_out),

        .altitude_out(altitude_out),
        .lidar_out(lidar_out),

        .data_ready(data_ready),
        .sensor_fault(sensor_fault)
    );

endmodule
