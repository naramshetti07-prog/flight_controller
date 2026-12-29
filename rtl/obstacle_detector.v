`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/14/2026 10:39:56 PM
// Design Name: 
// Module Name: obstacle_detector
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



module obstacle_detector (
    input  [15:0] distance_cm,
    input         sensor_valid,

    output reg    path_clear,
    output reg    obstacle_detected,
    output reg    critical_obstacle
);

    always @(*) begin

        // Default output values
        path_clear        = 1'b0;
        obstacle_detected = 1'b0;
        critical_obstacle = 1'b0;

        if (sensor_valid == 1'b1) begin

            if (distance_cm > 16'd150) begin
                path_clear = 1'b1;
            end

            else if (distance_cm > 16'd50) begin
                obstacle_detected = 1'b1;
            end

            else begin
                critical_obstacle = 1'b1;
            end

        end
    end

endmodule

