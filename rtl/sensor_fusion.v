
`timescale 1ns / 1ps

module sensor_fusion (
    input wire clk,
    input wire reset,
    input wire sensor_valid,

    input wire signed [15:0] gyro_x,
    input wire signed [15:0] gyro_y,
    input wire signed [15:0] gyro_z,

    input wire signed [15:0] accel_x,
    input wire signed [15:0] accel_y,

    output reg signed [15:0] roll_estimate,
    output reg signed [15:0] pitch_estimate,
    output reg signed [15:0] yaw_estimate,

    output reg fusion_valid
);

    // Intermediate calculations use 32-bit signed arithmetic.
    reg signed [31:0] roll_prediction;
    reg signed [31:0] pitch_prediction;
    reg signed [31:0] yaw_prediction;

    reg signed [31:0] roll_correction;
    reg signed [31:0] pitch_correction;

    always @(*) begin
        // Gyroscope prediction.
        roll_prediction =
            $signed(roll_estimate) +
            ($signed(gyro_x) >>> 4);

        pitch_prediction =
            $signed(pitch_estimate) +
            ($signed(gyro_y) >>> 4);

        yaw_prediction =
            $signed(yaw_estimate) +
            ($signed(gyro_z) >>> 4);

        // Accelerometer correction.
        // Near-level approximation:
        // accel_y estimates roll; -accel_x estimates pitch.
        roll_correction =
            ($signed(accel_y) - roll_prediction) >>> 3;

        pitch_correction =
            ((-$signed(accel_x)) - pitch_prediction) >>> 3;
    end

    always @(posedge clk) begin
        if (reset) begin
            roll_estimate  <= 16'sd0;
            pitch_estimate <= 16'sd0;
            yaw_estimate   <= 16'sd0;
            fusion_valid   <= 1'b0;
        end
        else begin
            fusion_valid <= sensor_valid;

            if (sensor_valid) begin
                roll_estimate <=
                    roll_prediction + roll_correction;

                pitch_estimate <=
                    pitch_prediction + pitch_correction;

                yaw_estimate <= yaw_prediction;
            end
        end
    end

endmodule
