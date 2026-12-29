`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/14/2026 10:45:11 PM
// Design Name: 
// Module Name: navigation_fsm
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



module navigation_fsm (
    input clk,
    input reset,

    input start_mission,
    input takeoff_complete,

    input front_clear,
    input left_clear,
    input right_clear,

    input delivery_zone,
    input delivery_complete,
    input home_reached,
    input landed,

    input emergency_request,

    output reg takeoff_cmd,
    output reg forward_cmd,
    output reg avoid_left_cmd,
    output reg avoid_right_cmd,
    output reg delivery_cmd,
    output reg return_cmd,
    output reg land_cmd,
    output reg emergency_mode,

    output reg [3:0] state
);

    // State encoding
    localparam IDLE       = 4'd0;
    localparam TAKEOFF    = 4'd1;
    localparam CRUISE     = 4'd2;
    localparam AVOID_LEFT = 4'd3;
    localparam AVOID_RIGHT= 4'd4;
    localparam DELIVERY   = 4'd5;
    localparam RETURN     = 4'd6;
    localparam LAND       = 4'd7;
    localparam EMERGENCY  = 4'd8;

    reg [3:0] next_state;

    // State register
    always @(posedge clk) begin
        if (reset)
            state <= IDLE;
        else
            state <= next_state;
    end

    // Next-state logic
    always @(*) begin

        next_state = state;

        case (state)

            IDLE: begin
                if (emergency_request)
                    next_state = EMERGENCY;
                else if (start_mission)
                    next_state = TAKEOFF;
            end

            TAKEOFF: begin
                if (emergency_request)
                    next_state = EMERGENCY;
                else if (takeoff_complete)
                    next_state = CRUISE;
            end

            CRUISE: begin
                if (emergency_request)
                    next_state = EMERGENCY;
                else if (!front_clear) begin
                    if (left_clear)
                        next_state = AVOID_LEFT;
                    else if (right_clear)
                        next_state = AVOID_RIGHT;
                    else
                        next_state = EMERGENCY;
                end
                else if (delivery_zone)
                    next_state = DELIVERY;
            end

            AVOID_LEFT: begin
                if (emergency_request)
                    next_state = EMERGENCY;
                else if (front_clear)
                    next_state = CRUISE;
                else if (!left_clear && right_clear)
                    next_state = AVOID_RIGHT;
                else if (!left_clear && !right_clear)
                    next_state = EMERGENCY;
            end

            AVOID_RIGHT: begin
                if (emergency_request)
                    next_state = EMERGENCY;
                else if (front_clear)
                    next_state = CRUISE;
                else if (!right_clear && left_clear)
                    next_state = AVOID_LEFT;
                else if (!right_clear && !left_clear)
                    next_state = EMERGENCY;
            end

            DELIVERY: begin
                if (emergency_request)
                    next_state = EMERGENCY;
                else if (delivery_complete)
                    next_state = RETURN;
            end

            RETURN: begin
                if (emergency_request)
                    next_state = EMERGENCY;
                else if (home_reached)
                    next_state = LAND;
            end

            LAND: begin
                if (landed)
                    next_state = IDLE;
            end

            EMERGENCY: begin
                // Remain in emergency state until reset
                next_state = EMERGENCY;
            end

            default: begin
                next_state = IDLE;
            end

        endcase
    end

    // Output logic
    always @(*) begin

        takeoff_cmd    = 1'b0;
        forward_cmd    = 1'b0;
        avoid_left_cmd = 1'b0;
        avoid_right_cmd= 1'b0;
        delivery_cmd   = 1'b0;
        return_cmd     = 1'b0;
        land_cmd       = 1'b0;
        emergency_mode = 1'b0;

        case (state)

            TAKEOFF: begin
                takeoff_cmd = 1'b1;
            end

            CRUISE: begin
                forward_cmd = 1'b1;
            end

            AVOID_LEFT: begin
                avoid_left_cmd = 1'b1;
            end

            AVOID_RIGHT: begin
                avoid_right_cmd = 1'b1;
            end

            DELIVERY: begin
                delivery_cmd = 1'b1;
            end

            RETURN: begin
                return_cmd = 1'b1;
            end

            LAND: begin
                land_cmd = 1'b1;
            end

            EMERGENCY: begin
                emergency_mode = 1'b1;
                land_cmd = 1'b1;
            end

            default: begin
                // IDLE: all outputs remain low
            end

        endcase
    end

endmodule

