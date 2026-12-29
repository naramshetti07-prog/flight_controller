`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 04:21:13 PM
// Design Name: 
// Module Name: motor_pwm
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
////////////////////////////////
module motor_pwm #(
    parameter PERIOD_CYCLES = 1000000,
    parameter MIN_PULSE_TICKS = 50000,
    parameter MAX_PULSE_TICKS = 100000
)(
    input clk,
    input reset,
    input enable,

    input [15:0] motor1_command,
    input [15:0] motor2_command,
    input [15:0] motor3_command,
    input [15:0] motor4_command,

    output [3:0] pwm_out
);

    reg [19:0] counter;

    wire [31:0] pulse_span;

    wire [31:0] pulse1;
    wire [31:0] pulse2;
    wire [31:0] pulse3;
    wire [31:0] pulse4;

    assign pulse_span =
        MAX_PULSE_TICKS - MIN_PULSE_TICKS;

    // Convert each 16-bit command into a pulse width
    assign pulse1 =
        MIN_PULSE_TICKS +
        (motor1_command * pulse_span) / 65535;

    assign pulse2 =
        MIN_PULSE_TICKS +
        (motor2_command * pulse_span) / 65535;

    assign pulse3 =
        MIN_PULSE_TICKS +
        (motor3_command * pulse_span) / 65535;

    assign pulse4 =
        MIN_PULSE_TICKS +
        (motor4_command * pulse_span) / 65535;

    // Shared PWM period counter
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

    // Four independent PWM outputs
    assign pwm_out[0] =
        enable && !reset && (counter < pulse1);

    assign pwm_out[1] =
        enable && !reset && (counter < pulse2);

    assign pwm_out[2] =
        enable && !reset && (counter < pulse3);

    assign pwm_out[3] =
        enable && !reset && (counter < pulse4);

endmodule
//////////////////////////////////////////////////



