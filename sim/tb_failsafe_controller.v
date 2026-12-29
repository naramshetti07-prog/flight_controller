`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 05:10:08 PM
// Design Name: 
// Module Name: tb_failsafe_controller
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

module tb_failsafe_controller;

    reg reset;
    reg system_enable;

    reg emergency_command;
    reg critical_obstacle;
    reg sensor_valid;
    reg battery_low;

    wire failsafe_active;
    wire motor_enable;
    wire payload_release_enable;

    failsafe_controller uut (
        .reset(reset),
        .system_enable(system_enable),

        .emergency_command(emergency_command),
        .critical_obstacle(critical_obstacle),
        .sensor_valid(sensor_valid),
        .battery_low(battery_low),

        .failsafe_active(failsafe_active),
        .motor_enable(motor_enable),
        .payload_release_enable(payload_release_enable)
    );

    task show_result;
        begin
            #5;
            $display(
                "Time=%0t | Failsafe=%b | Motor=%b | Payload=%b",
                $time,
                failsafe_active,
                motor_enable,
                payload_release_enable
            );
        end
    endtask

    initial begin

        // Test 1: Reset
        reset = 1;
        system_enable = 0;
        emergency_command = 0;
        critical_obstacle = 0;
        sensor_valid = 1;
        battery_low = 0;
        show_result;

        // Test 2: Normal operation
        reset = 0;
        system_enable = 1;
        show_result;

        // Test 3: Emergency command
        emergency_command = 1;
        show_result;
        emergency_command = 0;

        // Test 4: Critical obstacle
        critical_obstacle = 1;
        show_result;
        critical_obstacle = 0;

        // Test 5: Invalid sensor
        sensor_valid = 0;
        show_result;
        sensor_valid = 1;

        // Test 6: Low battery
        battery_low = 1;
        show_result;
        battery_low = 0;

        // Test 7: System disabled
        system_enable = 0;
        show_result;

        #10;
        $finish;

    end

endmodule
