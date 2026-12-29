`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 04:15:22 PM
// Design Name: 
// Module Name: quad_mixerv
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



module quad_mixerv (
    input [15:0] throttle,

    input signed [15:0] roll_correction,
    input signed [15:0] pitch_correction,
    input signed [15:0] yaw_correction,

    output reg [15:0] motor1,
    output reg [15:0] motor2,
    output reg [15:0] motor3,
    output reg [15:0] motor4
);

    // Extend all inputs to 19-bit signed values
    wire signed [18:0] t;
    wire signed [18:0] r;
    wire signed [18:0] p;
    wire signed [18:0] y;

    assign t = {3'b000, throttle};
    assign r = {{3{roll_correction[15]}}, roll_correction};
    assign p = {{3{pitch_correction[15]}}, pitch_correction};
    assign y = {{3{yaw_correction[15]}}, yaw_correction};

    // Four motor mixing equations
    wire signed [18:0] mix1;
    wire signed [18:0] mix2;
    wire signed [18:0] mix3;
    wire signed [18:0] mix4;

    assign mix1 = t + p + r - y;
    assign mix2 = t + p - r + y;
    assign mix3 = t - p - r - y;
    assign mix4 = t - p + r + y;

    // Saturation logic: motor commands limited to 0-65535
    always @(*) begin

        // Motor 1
        if (mix1 < 0)
            motor1 = 16'd0;
        else if (mix1 > 19'sd65535)
            motor1 = 16'hFFFF;
        else
            motor1 = mix1[15:0];

        // Motor 2
        if (mix2 < 0)
            motor2 = 16'd0;
        else if (mix2 > 19'sd65535)
            motor2 = 16'hFFFF;
        else
            motor2 = mix2[15:0];

        // Motor 3
        if (mix3 < 0)
            motor3 = 16'd0;
        else if (mix3 > 19'sd65535)
            motor3 = 16'hFFFF;
        else
            motor3 = mix3[15:0];

        // Motor 4
        if (mix4 < 0)
            motor4 = 16'd0;
        else if (mix4 > 19'sd65535)
            motor4 = 16'hFFFF;
        else
            motor4 = mix4[15:0];

    end

endmodule

