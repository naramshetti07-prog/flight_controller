 `timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 03:58:14 PM
// Design Name: 
// Module Name: altitude_controller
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


module altitude_controller (
    input clk,
    input reset,
    input enable,

input signed [15:0] target_altitude,
    input signed [15:0] measured_altitude,

input signed [7:0] kp,
    input signed [7:0] ki,
    input signed [7:0] kd,

output signed [15:0] altitude_output
);

pid_controller altitude_pid (
        .clk(clk),
        .reset(reset),
        .enable(enable),

.setpoint(target_altitude),
        .measured_value(measured_altitude),

.kp(kp),
        .ki(ki),
        .kd(kd),

.control_output(altitude_output)
    );

endmodule