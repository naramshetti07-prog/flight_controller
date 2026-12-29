`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 04:22:20 PM
// Design Name: 
// Module Name: tb_motor_pwm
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

module tb_motor_pwm;

    reg clk;
    reg reset;
    reg enable;

    reg [15:0] motor1_command;
    reg [15:0] motor2_command;
    reg [15:0] motor3_command;
    reg [15:0] motor4_command;

    wire [3:0] pwm_out;

    motor_pwm #(
        .PERIOD_CYCLES(1000),
        .MIN_PULSE_TICKS(50),
        .MAX_PULSE_TICKS(100)
    ) uut (
        .clk(clk),
        .reset(reset),
        .enable(enable),

        .motor1_command(motor1_command),
        .motor2_command(motor2_command),
        .motor3_command(motor3_command),
        .motor4_command(motor4_command),

        .pwm_out(pwm_out)
    );

    // 50 MHz clock
    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    initial begin

        $monitor(
            "Time=%0t | PWM=%b",
            $time, pwm_out
        );

        reset = 1;
        enable = 0;

        motor1_command = 16'd0;
        motor2_command = 16'd32768;
        motor3_command = 16'd65535;
        motor4_command = 16'd16384;

        #40;
        reset = 0;
        enable = 1;

        // Allow more than two complete PWM periods
        repeat (2100)
            @(posedge clk);

        // Disable all PWM outputs
        @(negedge clk);
        enable = 0;

        #40;
        $finish;

    end

endmodule

