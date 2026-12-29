`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 10:34:36 PM
// Design Name: 
// Module Name: sensor_interface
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

module sensor_interface (
    input wire clk,
    input wire reset,

    // Sensor status
    input wire sensor_valid,
    input wire fusion_valid,

    // Raw IMU readings
    input wire signed [15:0] gyro_x,
    input wire signed [15:0] gyro_y,
    input wire signed [15:0] gyro_z,

    input wire signed [15:0] accel_x,
    input wire signed [15:0] accel_y,
    input wire signed [15:0] accel_z,

    // Fused attitude estimates
    input wire signed [15:0] roll_estimate,
    input wire signed [15:0] pitch_estimate,
    input wire signed [15:0] yaw_estimate,

    // Other sensors
    input wire [15:0] altitude_measured,
    input wire [15:0] lidar_front,

    // Captured sensor outputs
    output reg signed [15:0] gyro_x_out,
    output reg signed [15:0] gyro_y_out,
    output reg signed [15:0] gyro_z_out,

    output reg signed [15:0] accel_x_out,
    output reg signed [15:0] accel_y_out,
    output reg signed [15:0] accel_z_out,

    output reg signed [15:0] roll_out,
    output reg signed [15:0] pitch_out,
    output reg signed [15:0] yaw_out,

    output reg [15:0] altitude_out,
    output reg [15:0] lidar_out,

    output reg data_ready,
    output reg sensor_fault
);

    always @(posedge clk) begin
        if (reset) begin
            gyro_x_out <= 0;
            gyro_y_out <= 0;
            gyro_z_out <= 0;

            accel_x_out <= 0;
            accel_y_out <= 0;
            accel_z_out <= 0;

            roll_out <= 0;
            pitch_out <= 0;
            yaw_out <= 0;

            altitude_out <= 0;
            lidar_out <= 0;

            data_ready <= 0;
            sensor_fault <= 0;
        end
        else begin
            // Default: data-ready is a one-clock pulse.
            data_ready <= 0;

            // Record sensor failure until system reset.
            if (!sensor_valid)
                sensor_fault <= 1'b1;

            // Capture only when both sensor and fusion data are valid.
            if (sensor_valid && fusion_valid) begin
                gyro_x_out <= gyro_x;
                gyro_y_out <= gyro_y;
                gyro_z_out <= gyro_z;

                accel_x_out <= accel_x;
                accel_y_out <= accel_y;
                accel_z_out <= accel_z;

                roll_out <= roll_estimate;
                pitch_out <= pitch_estimate;
                yaw_out <= yaw_estimate;

                altitude_out <= altitude_measured;
                lidar_out <= lidar_front;

                data_ready <= 1'b1;
            end
        end
    end

endmodule

