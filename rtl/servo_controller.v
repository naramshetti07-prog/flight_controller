`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 04:44:02 PM
// Design Name: 
// Module Name: servo_controller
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



module servo_controller #(
    parameter PERIOD_CYCLES = 1000000,
    parameter MIN_PULSE_TICKS = 50000,
    parameter MAX_PULSE_TICKS = 100000
)(
    input clk,
    input reset,
    input enable,

    input [7:0] servo_angle,

    output servo_pwm
);

    reg [19:0] counter;

    wire [7:0] angle_limited;
    wire [31:0] pulse_span;
    wire [31:0] pulse_width;

    // Limit servo angle to 0-180 degrees
    assign angle_limited =
        (servo_angle > 8'd180) ? 8'd180 : servo_angle;

    assign pulse_span =
        MAX_PULSE_TICKS - MIN_PULSE_TICKS;

    // Map 0-180 degrees to 1-2 ms pulse width
    assign pulse_width =
        MIN_PULSE_TICKS +
        (angle_limited * pulse_span) / 180;

    // PWM period counter
    always @(posedge clk) begin

        if (reset) begin
            counter <= 20'd0;
        end

        else if (counter >= PERIOD_CYCLES - 1) begin
            counter <= 20'd0;
        end

        else begin
            counter <= counter + 1'b1;
        end

    end

    // Servo PWM output
    assign servo_pwm =
        enable && !reset && (counter < pulse_width);

endmodule
