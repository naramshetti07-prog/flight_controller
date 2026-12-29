`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 07:35:53 PM
// Design Name: 
// Module Name: register_bank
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


module register_bank (
    input wire clk,
    input wire reset,

    // Internal register write interface
    input wire wr_en,
    input wire [7:0] wr_addr,
    input wire [15:0] wr_data,

    // Internal register read interface
    input wire [7:0] rd_addr,
    output reg [15:0] rd_data,

    // Flight configuration outputs
    output reg [15:0] control_reg,
    output reg [15:0] target_altitude,
    output reg signed [15:0] roll_setpoint,
    output reg signed [15:0] pitch_setpoint,
    output reg signed [15:0] yaw_setpoint,
    output reg [15:0] throttle_cmd,
    output reg [15:0] obstacle_warning_threshold,
    output reg [15:0] obstacle_critical_threshold,
    output reg [15:0] servo_cmd,

    // Live flight status inputs
    input wire [15:0] status_in,
    input wire [15:0] altitude_measured,

    // IMU sensor inputs
    input wire signed [15:0] gyro_x,
    input wire signed [15:0] gyro_y,
    input wire signed [15:0] gyro_z,

    input wire signed [15:0] accel_x,
    input wire signed [15:0] accel_y,
    input wire signed [15:0] accel_z,

    // Obstacle sensor input
    input wire [15:0] lidar_front,

    // Fault status
    input wire [15:0] fault_status,

    // Motor command feedback
    input wire [15:0] motor1_cmd,
    input wire [15:0] motor2_cmd,
    input wire [15:0] motor3_cmd,
    input wire [15:0] motor4_cmd
);

    // Register addresses
    localparam REG_CONTROL          = 8'h00;
    localparam REG_TARGET_ALT       = 8'h02;
    localparam REG_ROLL_SP          = 8'h04;
    localparam REG_PITCH_SP         = 8'h06;
    localparam REG_YAW_SP           = 8'h08;
    localparam REG_THROTTLE         = 8'h0A;
    localparam REG_OBS_WARNING      = 8'h0C;
    localparam REG_OBS_CRITICAL     = 8'h0E;
    localparam REG_SERVO            = 8'h10;

    localparam REG_STATUS           = 8'h12;
    localparam REG_ALTITUDE         = 8'h14;

    localparam REG_GYRO_X           = 8'h16;
    localparam REG_GYRO_Y           = 8'h18;
    localparam REG_GYRO_Z           = 8'h1A;

    localparam REG_ACCEL_X          = 8'h1C;
    localparam REG_ACCEL_Y          = 8'h1E;
    localparam REG_ACCEL_Z          = 8'h20;

    localparam REG_LIDAR_FRONT      = 8'h22;
    localparam REG_FAULT_STATUS     = 8'h24;

    localparam REG_MOTOR1           = 8'h26;
    localparam REG_MOTOR2           = 8'h28;
    localparam REG_MOTOR3           = 8'h2A;
    localparam REG_MOTOR4           = 8'h2C;

    // Synchronous active-high reset and register writes
    always @(posedge clk) begin
        if (reset) begin
            control_reg                <= 16'h0000;
            target_altitude            <= 16'h0000;

            roll_setpoint              <= 16'sd0;
            pitch_setpoint             <= 16'sd0;
            yaw_setpoint               <= 16'sd0;

            throttle_cmd               <= 16'h0000;

            obstacle_warning_threshold <= 16'd150;
            obstacle_critical_threshold<= 16'd50;

            servo_cmd                  <= 16'h0000;
        end
        else if (wr_en) begin
            case (wr_addr)

                REG_CONTROL:
                    control_reg <= wr_data;

                REG_TARGET_ALT:
                    target_altitude <= wr_data;

                REG_ROLL_SP:
                    roll_setpoint <= wr_data;

                REG_PITCH_SP:
                    pitch_setpoint <= wr_data;

                REG_YAW_SP:
                    yaw_setpoint <= wr_data;

                REG_THROTTLE:
                    throttle_cmd <= wr_data;

                REG_OBS_WARNING:
                    obstacle_warning_threshold <= wr_data;

                REG_OBS_CRITICAL:
                    obstacle_critical_threshold <= wr_data;

                REG_SERVO:
                    servo_cmd <= wr_data;

                default: begin
                    // Read-only or invalid address:
                    // no register is modified.
                end

            endcase
        end
    end

    // Combinational read multiplexer
    always @(*) begin

        rd_data = 16'h0000;

        case (rd_addr)

            REG_CONTROL:
                rd_data = control_reg;

            REG_TARGET_ALT:
                rd_data = target_altitude;

            REG_ROLL_SP:
                rd_data = roll_setpoint;

            REG_PITCH_SP:
                rd_data = pitch_setpoint;

            REG_YAW_SP:
                rd_data = yaw_setpoint;

            REG_THROTTLE:
                rd_data = throttle_cmd;

            REG_OBS_WARNING:
                rd_data = obstacle_warning_threshold;

            REG_OBS_CRITICAL:
                rd_data = obstacle_critical_threshold;

            REG_SERVO:
                rd_data = servo_cmd;

            REG_STATUS:
                rd_data = status_in;

            REG_ALTITUDE:
                rd_data = altitude_measured;

            REG_GYRO_X:
                rd_data = gyro_x;

            REG_GYRO_Y:
                rd_data = gyro_y;

            REG_GYRO_Z:
                rd_data = gyro_z;

            REG_ACCEL_X:
                rd_data = accel_x;

            REG_ACCEL_Y:
                rd_data = accel_y;

            REG_ACCEL_Z:
                rd_data = accel_z;

            REG_LIDAR_FRONT:
                rd_data = lidar_front;

            REG_FAULT_STATUS:
                rd_data = fault_status;

            REG_MOTOR1:
                rd_data = motor1_cmd;

            REG_MOTOR2:
                rd_data = motor2_cmd;

            REG_MOTOR3:
                rd_data = motor3_cmd;

            REG_MOTOR4:
                rd_data = motor4_cmd;

            default:
                rd_data = 16'h0000;

        endcase

    end

endmodule
