`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 10:54:34 PM
// Design Name: 
// Module Name: tb_sensor_interface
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

module tb_sensor_interface;

    reg clk, reset;
    reg sensor_valid, fusion_valid;

    reg signed [15:0] gyro_x, gyro_y, gyro_z;
    reg signed [15:0] accel_x, accel_y, accel_z;

    reg signed [15:0] roll_estimate;
    reg signed [15:0] pitch_estimate;
    reg signed [15:0] yaw_estimate;

    reg [15:0] altitude_measured;
    reg [15:0] lidar_front;

    wire signed [15:0] gyro_x_out, gyro_y_out, gyro_z_out;
    wire signed [15:0] accel_x_out, accel_y_out, accel_z_out;

    wire signed [15:0] roll_out, pitch_out, yaw_out;
    wire [15:0] altitude_out, lidar_out;

    wire data_ready;
    wire sensor_fault;

    integer errors;

    sensor_interface uut (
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
        fusion_valid = 0;

        gyro_x = 0;
        gyro_y = 0;
        gyro_z = 0;

        accel_x = 0;
        accel_y = 0;
        accel_z = 0;

        roll_estimate = 0;
        pitch_estimate = 0;
        yaw_estimate = 0;

        altitude_measured = 0;
        lidar_front = 0;

        errors = 0;

        $display("--------------------------------");
        $display(" SENSOR INTERFACE TEST");
        $display("--------------------------------");

        // Test 1: Reset.
        repeat (2) @(posedge clk);
        #1;
        check(data_ready == 0 && sensor_fault == 0 &&
              altitude_out == 0 && lidar_out == 0,
              "Reset initializes interface");

        // Test 2: Capture valid sensor data.
        @(negedge clk);
        reset = 0;
        sensor_valid = 1;
        fusion_valid = 1;

        gyro_x = 120;
        gyro_y = -80;
        gyro_z = 40;

        accel_x = 250;
        accel_y = -250;
        accel_z = 1000;

        roll_estimate = 35;
        pitch_estimate = -25;
        yaw_estimate = 15;

        altitude_measured = 120;
        lidar_front = 300;

        @(posedge clk);
        #1;

        check(data_ready == 1 &&
              gyro_x_out == 120 &&
              altitude_out == 120 &&
              lidar_out == 300,
              "Valid sensor data captured");

        // Test 3: Attitude estimates captured.
        check(roll_out == 35 &&
              pitch_out == -25 &&
              yaw_out == 15,
              "Fused attitude values captured");

        // Test 4: Invalid sensor data.
        @(negedge clk);
        sensor_valid = 0;
        fusion_valid = 0;

        gyro_x = 999;
        altitude_measured = 999;
        lidar_front = 999;

        @(posedge clk);
        #1;

        check(data_ready == 0 &&
              sensor_fault == 1 &&
              gyro_x_out == 120 &&
              altitude_out == 120 &&
              lidar_out == 300,
              "Sensor failure detected and old data held");

        // Test 5: Sensor valid but fusion invalid.
        @(negedge clk);
        sensor_valid = 1;
        fusion_valid = 0;

        @(posedge clk);
        #1;

        check(data_ready == 0 &&
              altitude_out == 120 &&
              sensor_fault == 1,
              "Invalid fusion prevents data capture");

        // Test 6: Reset clears sensor fault.
        @(negedge clk);
        reset = 1;

        @(posedge clk);
        #1;

        check(sensor_fault == 0 &&
              data_ready == 0 &&
              altitude_out == 0,
              "Reset clears sensor fault");

        $display("--------------------------------");
        $display("TOTAL TESTS = 6");
        $display("ERRORS = %0d", errors);

        if (errors == 0)
            $display("SENSOR INTERFACE TEST PASS");
        else
            $display("SENSOR INTERFACE TEST FAIL");

        $display("--------------------------------");

        $finish;
    end

endmodule
