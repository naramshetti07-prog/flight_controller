`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 11:15:16 PM
// Design Name: 
// Module Name: tb_sensor_chain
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

module tb_sensor_chain;

    reg clk;
    reg reset;
    reg [2:0] scenario;

    wire signed [15:0] gyro_x, gyro_y, gyro_z;
    wire signed [15:0] accel_x, accel_y, accel_z;
    wire [15:0] altitude_measured;
    wire [15:0] lidar_front;
    wire sensor_valid;

    wire signed [15:0] roll_estimate;
    wire signed [15:0] pitch_estimate;
    wire signed [15:0] yaw_estimate;
    wire fusion_valid;

    wire signed [15:0] gyro_x_out, gyro_y_out, gyro_z_out;
    wire signed [15:0] accel_x_out, accel_y_out, accel_z_out;
    wire signed [15:0] roll_out, pitch_out, yaw_out;
    wire [15:0] altitude_out, lidar_out;

    wire data_ready;
    wire sensor_fault;

    integer errors;

    sensor_simulator sensor_model (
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

    always #5 clk = ~clk;

    task wait_cycles;
        input integer count;
        integer i;
        begin
            for (i = 0; i < count; i = i + 1) begin
                @(posedge clk);
                #1;
            end
        end
    endtask

    initial begin
        clk = 0;
        reset = 1;
        scenario = 3'd0;
        errors = 0;

        $display("----------------------------------");
        $display(" SENSOR CHAIN INTEGRATION TEST");
        $display("----------------------------------");

        wait_cycles(3);
        reset = 0;

        // Test 1: Normal sensor readings.
        scenario = 3'd0;
        wait_cycles(6);

        if (altitude_out == 16'd120 &&
            lidar_out == 16'd300 &&
            data_ready == 1'b1) begin
            $display("PASS: Normal sensor data captured");
        end
        else begin
            $display("FAIL: Normal sensor data capture");
            errors = errors + 1;
        end

        // Test 2: Roll disturbance.
        scenario = 3'd1;
        wait_cycles(8);

        if (gyro_x_out == 16'sd120 &&
            roll_out != 16'sd0) begin
            $display("PASS: Roll disturbance propagated");
        end
        else begin
            $display("FAIL: Roll disturbance propagation");
            errors = errors + 1;
        end

        // Test 3: Sensor failure.
        scenario = 3'd6;
        wait_cycles(5);

        if (sensor_fault == 1'b1 &&
            data_ready == 1'b0) begin
            $display("PASS: Sensor failure detected");
        end
        else begin
            $display("FAIL: Sensor failure detection");
            errors = errors + 1;
        end

        $display("----------------------------------");
        $display("TOTAL TESTS = 3");
        $display("ERRORS      = %0d", errors);

        if (errors == 0)
            $display("SENSOR CHAIN TEST PASS");
        else
            $display("SENSOR CHAIN TEST FAIL");

        $display("----------------------------------");

        $finish;
    end

endmodule
