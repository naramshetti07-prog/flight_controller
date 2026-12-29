`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/14/2026 10:40:59 PM
// Design Name: 
// Module Name: tb_obstacle_detector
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

module tb_obstacle_detector;

    reg  [15:0] distance_cm;
    reg         sensor_valid;

    wire        path_clear;
    wire        obstacle_detected;
    wire        critical_obstacle;

    // Instantiate the obstacle detector
    obstacle_detector uut (
        .distance_cm(distance_cm),
        .sensor_valid(sensor_valid),
        .path_clear(path_clear),
        .obstacle_detected(obstacle_detected),
        .critical_obstacle(critical_obstacle)
    );

    initial begin

        $monitor(
            "Time=%0t | Distance=%d cm | Valid=%b | Clear=%b | Obstacle=%b | Critical=%b",
            $time,
            distance_cm,
            sensor_valid,
            path_clear,
            obstacle_detected,
            critical_obstacle
        );

        // Test 1: Clear path
        distance_cm = 16'd200;
        sensor_valid = 1'b1;
        #20;

        // Test 2: Obstacle detected
        distance_cm = 16'd100;
        #20;

        // Test 3: Critical obstacle
        distance_cm = 16'd30;
        #20;

        // Test 4: Boundary condition
        distance_cm = 16'd150;
        #20;

        // Test 5: Critical boundary condition
        distance_cm = 16'd50;
        #20;

        // Test 6: Invalid sensor data
        distance_cm = 16'd200;
        sensor_valid = 1'b0;
        #20;

        $finish;

    end

endmodule

