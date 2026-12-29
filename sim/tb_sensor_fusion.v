`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 10:49:31 PM
// Design Name: 
// Module Name: tb_sensor_fusion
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

module tb_sensor_fusion;

    reg clk;
    reg reset;
    reg sensor_valid;

    reg signed [15:0] gyro_x, gyro_y, gyro_z;
    reg signed [15:0] accel_x, accel_y;

    wire signed [15:0] roll_estimate;
    wire signed [15:0] pitch_estimate;
    wire signed [15:0] yaw_estimate;
    wire fusion_valid;

    integer errors;
    reg signed [15:0] previous_roll;

    sensor_fusion uut (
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

    always #5 clk = ~clk;

    task check;
        input condition;
        input [8*55-1:0] test_name;
        begin
            if (condition)
                $display("PASS: %0s", test_name);
            else begin
                $display("FAIL: %0s", test_name);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        clk = 0;
        reset = 1;
        sensor_valid = 0;

        gyro_x = 0;
        gyro_y = 0;
        gyro_z = 0;
        accel_x = 0;
        accel_y = 0;

        errors = 0;
        previous_roll = 0;

        $display("--------------------------------");
        $display(" SENSOR FUSION TEST");
        $display("--------------------------------");

        // Reset
        repeat (2) @(posedge clk);
        #1 reset = 0;

        check(roll_estimate == 0 &&
              pitch_estimate == 0 &&
              yaw_estimate == 0,
              "Reset initializes attitude estimates");

        // Valid normal readings
        sensor_valid = 1;
        gyro_x = 0;
        gyro_y = 0;
        gyro_z = 0;
        accel_x = 0;
        accel_y = 0;

        @(posedge clk);
        #1;

        check(fusion_valid == 1,
              "Valid sensor data accepted");

        // Positive roll response
        gyro_x = 120;
        accel_y = 250;

        repeat (5) @(posedge clk);
        #1;

        check(roll_estimate > 0,
              "Positive roll response");

        // Negative pitch response
        gyro_x = 0;
        gyro_y = -120;
        accel_x = 250;
        accel_y = 0;

        repeat (5) @(posedge clk);
        #1;

        check(pitch_estimate < 0,
              "Negative pitch response");

        // Positive yaw response
        gyro_y = 0;
        gyro_z = 160;

        repeat (4) @(posedge clk);
        #1;

        check(yaw_estimate > 0,
              "Positive yaw response");

        // Invalid sensor data: estimates must hold
        sensor_valid = 0;
        gyro_x = 1000;
        gyro_y = 1000;
        gyro_z = 1000;

        previous_roll = roll_estimate;

        repeat (3) @(posedge clk);
        #1;

        check(fusion_valid == 0 &&
              roll_estimate == previous_roll,
              "Invalid data holds previous estimate");

        $display("--------------------------------");
        $display("TOTAL TESTS = 6");
        $display("ERRORS = %0d", errors);

        if (errors == 0)
            $display("SENSOR FUSION TEST PASS");
        else
            $display("SENSOR FUSION TEST FAIL");

        $display("--------------------------------");

        $finish;
    end

endmodule

