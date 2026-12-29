`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/14/2026 10:46:03 PM
// Design Name: 
// Module Name: tb_navigation_fsm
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

module tb_navigation_fsm;

    reg clk;
    reg reset;

    reg start_mission;
    reg takeoff_complete;

    reg front_clear;
    reg left_clear;
    reg right_clear;

    reg delivery_zone;
    reg delivery_complete;
    reg home_reached;
    reg landed;

    reg emergency_request;

    wire takeoff_cmd;
    wire forward_cmd;
    wire avoid_left_cmd;
    wire avoid_right_cmd;
    wire delivery_cmd;
    wire return_cmd;
    wire land_cmd;
    wire emergency_mode;

    wire [3:0] state;

    navigation_fsm uut (
        .clk(clk),
        .reset(reset),

        .start_mission(start_mission),
        .takeoff_complete(takeoff_complete),

        .front_clear(front_clear),
        .left_clear(left_clear),
        .right_clear(right_clear),

        .delivery_zone(delivery_zone),
        .delivery_complete(delivery_complete),
        .home_reached(home_reached),
        .landed(landed),

        .emergency_request(emergency_request),

        .takeoff_cmd(takeoff_cmd),
        .forward_cmd(forward_cmd),
        .avoid_left_cmd(avoid_left_cmd),
        .avoid_right_cmd(avoid_right_cmd),
        .delivery_cmd(delivery_cmd),
        .return_cmd(return_cmd),
        .land_cmd(land_cmd),
        .emergency_mode(emergency_mode),

        .state(state)
    );

    // 50 MHz clock: 20 ns period
    always #10 clk = ~clk;

    initial begin

        $monitor(
            "Time=%0t | State=%d | Takeoff=%b | Forward=%b | Left=%b | Right=%b | Delivery=%b | Return=%b | Land=%b | Emergency=%b",
            $time, state,
            takeoff_cmd, forward_cmd,
            avoid_left_cmd, avoid_right_cmd,
            delivery_cmd, return_cmd,
            land_cmd, emergency_mode
        );

        // Initialize signals
        clk = 0;
        reset = 1;

        start_mission = 0;
        takeoff_complete = 0;

        front_clear = 1;
        left_clear = 1;
        right_clear = 1;

        delivery_zone = 0;
        delivery_complete = 0;
        home_reached = 0;
        landed = 0;

        emergency_request = 0;

        #35;
        reset = 0;

        // Start mission
        #20;
        start_mission = 1;

        #20;
        start_mission = 0;

        // Complete takeoff
        #20;
        takeoff_complete = 1;

        #20;
        takeoff_complete = 0;

        // Obstacle ahead: choose left
        #20;
        front_clear = 0;
        left_clear = 1;
        right_clear = 1;

        #40;
        front_clear = 1;

        // Reach delivery zone
        #40;
        delivery_zone = 1;

        #20;
        delivery_zone = 0;

        // Complete delivery
        #20;
        delivery_complete = 1;

        #20;
        delivery_complete = 0;

        // Reach home
        #40;
        home_reached = 1;

        #20;
        home_reached = 0;

        // Complete landing
        #40;
        landed = 1;

        #20;
        landed = 0;

        // Start another mission to test emergency
        #40;
        start_mission = 1;

        #20;
        start_mission = 0;

        #20;
        takeoff_complete = 1;

        #20;
        takeoff_complete = 0;

        #20;
        front_clear = 0;
        left_clear = 0;
        right_clear = 0;

        #40;

        $finish;

    end

endmodule

