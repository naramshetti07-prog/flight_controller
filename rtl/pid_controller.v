`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/14/2026 11:10:10 PM
// Design Name: 
// Module Name: pid_controller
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


module pid_controller (
    input clk,
    input reset,
    input enable,

    input signed [15:0] setpoint,
    input signed [15:0] measured_value,

    input signed [7:0] kp,
    input signed [7:0] ki,
    input signed [7:0] kd,

    output reg signed [15:0] control_output
);

    reg signed [16:0] previous_error;
    reg signed [31:0] integral;

    wire signed [16:0] error;
    wire signed [16:0] derivative;

    wire signed [31:0] p_term;
    wire signed [31:0] i_increment;
    wire signed [31:0] d_term;
    wire signed [31:0] control_sum;

    // Extend inputs before subtraction to prevent 16-bit overflow
    assign error =
        {setpoint[15], setpoint} -
        {measured_value[15], measured_value};

    assign derivative = error - previous_error;

    // PID calculations
    assign p_term = error * kp;
    assign i_increment = error * ki;
    assign d_term = derivative * kd;

    assign control_sum =
        p_term + integral + i_increment + d_term;

    // Sequential PID controller
    always @(posedge clk) begin

        if (reset) begin
            previous_error <= 17'sd0;
            integral <= 32'sd0;
            control_output <= 16'sd0;
        end

        else if (enable) begin

            previous_error <= error;
            integral <= integral + i_increment;

            // Output saturation
            if (control_sum > 32'sd32767)
                control_output <= 16'sd32767;

            else if (control_sum < -32'sd32768)
                control_output <= -16'sd32768;

            else
                control_output <= control_sum[15:0];

        end
    end

endmodule


