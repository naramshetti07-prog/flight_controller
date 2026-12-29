`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 05:13:28 PM
// Design Name: 
// Module Name: watchdog_timer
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


module watchdog_timer #(
    parameter TIMEOUT_CYCLES = 50000000
)(
    input clk,
    input reset,
    input enable,
    input heartbeat,

    output reg watchdog_expired,
    output wire system_reset_request
);

    reg [31:0] counter;

    always @(posedge clk) begin

        if (reset) begin
            counter <= 32'd0;
            watchdog_expired <= 1'b0;
        end

        else if (!enable) begin
            counter <= 32'd0;
            watchdog_expired <= 1'b0;
        end

        else if (!watchdog_expired) begin

            if (heartbeat) begin
                counter <= 32'd0;
            end

            else if (counter >= TIMEOUT_CYCLES - 1) begin
                watchdog_expired <= 1'b1;
            end

            else begin
                counter <= counter + 1'b1;
            end

        end

    end

    assign system_reset_request = watchdog_expired;

endmodule

