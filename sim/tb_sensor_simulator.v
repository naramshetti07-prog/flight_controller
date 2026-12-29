`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 10:39:33 PM
// Design Name: 
// Module Name: tb_sensor_simulator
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

module tb_sensor_simulator;

    reg clk;
    reg reset;
    reg [2:0] scenario;

    wire signed [15:0] gyro_x, gyro_y, gyro_z;
    wire signed [15:0] accel_x, accel_y, accel_z;
    wire [15:0] altitude_measured;
    wire [15:0] lidar_front;
    wire sensor_valid;

    integer errors;

    sensor_simulator uut (
        .clk(clk),
        .reset(reset),
        .scenario(scenario),
        .gyro_x(gyro_x),
        .gyro_y(gyro_y),
        .gyro_z(gyro_z),
        .accel_x(accel_x),
        .accel_y(accel_y),
        .accel_z(accel_z),
        .altitude_measured(altitude_measured),
        .lidar_front(lidar_front),
        .sensor_valid(sensor_valid)
    );

    always #5 clk = ~clk;

    task check;
        input condition;
        input [8*50-1:0] test_name;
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
        scenario = 0;
        errors = 0;

        repeat (2) @(posedge clk);
        #1 reset = 0;

        scenario = 0;
        @(posedge clk); #1;
        check(sensor_valid && altitude_measured == 120 &&
              lidar_front == 300, "Normal flight");

        scenario = 1;
        @(posedge clk); #1;
        check(gyro_x == 120 && accel_x == 250,
              "Roll disturbance");

        scenario = 2;
        @(posedge clk); #1;
        check(gyro_y == -120 && accel_y == -250,
              "Pitch disturbance");

        scenario = 3;
        @(posedge clk); #1;
        check(altitude_measured == 40,
              "Low altitude");

        scenario = 4;
        @(posedge clk); #1;
        check(lidar_front == 100,
              "Obstacle warning");

        scenario = 5;
        @(posedge clk); #1;
        check(lidar_front == 30,
              "Critical obstacle");

        scenario = 6;
        @(posedge clk); #1;
        check(sensor_valid == 0,
              "Sensor failure");

        $display("TOTAL TESTS = 7");
        $display("ERRORS = %0d", errors);

        if (errors == 0)
            $display("SENSOR SIMULATOR TEST PASS");
        else
            $display("SENSOR SIMULATOR TEST FAIL");

        $finish;
    end

endmodule
