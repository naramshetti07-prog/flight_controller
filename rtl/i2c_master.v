
`timescale 1ns / 1ps

module i2c_master #(
    parameter CLK_DIV = 250
)(
    input clk,
    input reset,
    input start,

    input [6:0] slave_addr,
    input [7:0] write_data,

    output reg scl,
    inout sda,

    output reg busy,
    output reg done,
    output reg ack_error
);

    localparam IDLE       = 4'd0;
    localparam START_A    = 4'd1;
    localparam START_B    = 4'd2;
    localparam BIT_LOW    = 4'd3;
    localparam BIT_HIGH   = 4'd4;
    localparam ACK_LOW    = 4'd5;
    localparam ACK_HIGH   = 4'd6;
    localparam ACK_SAMPLE = 4'd7;
    localparam DATA_LOW   = 4'd8;
    localparam DATA_HIGH  = 4'd9;
    localparam DACK_LOW   = 4'd10;
    localparam DACK_HIGH  = 4'd11;
    localparam DACK_SAMPLE= 4'd12;
    localparam STOP_LOW   = 4'd13;
    localparam STOP_HIGH  = 4'd14;
    localparam STOP_REL   = 4'd15;

    reg [3:0] state;
    reg [31:0] clk_count;

    reg [7:0] shift_reg;
    reg [2:0] bit_count;

    reg sda_drive_low;

    // Open-drain SDA interface
    assign sda = sda_drive_low ? 1'b0 : 1'bz;

    always @(posedge clk) begin

        if (reset) begin
            state         <= IDLE;
            clk_count     <= 0;
            shift_reg     <= 0;
            bit_count     <= 0;
            scl           <= 1'b1;
            sda_drive_low <= 1'b0;
            busy          <= 1'b0;
            done          <= 1'b0;
            ack_error     <= 1'b0;
        end

        else begin

            done <= 1'b0;

            if (state == IDLE) begin

                clk_count     <= 0;
                scl           <= 1'b1;
                sda_drive_low <= 1'b0;
                busy          <= 1'b0;

                if (start) begin
                    shift_reg <= {slave_addr, 1'b0};
                    bit_count <= 3'd7;
                    busy      <= 1'b1;
                    ack_error <= 1'b0;
                    state     <= START_A;
                end

            end

            else if (clk_count < CLK_DIV - 1) begin
                clk_count <= clk_count + 1'b1;
            end

            else begin

                clk_count <= 0;

                case (state)

                    START_A: begin
                        scl           <= 1'b1;
                        sda_drive_low <= 1'b0;
                        state         <= START_B;
                    end

                    START_B: begin
                        scl           <= 1'b1;
                        sda_drive_low <= 1'b1;
                        state         <= BIT_LOW;
                    end

                    // Transmit address bits
                    BIT_LOW: begin
                        scl <= 1'b0;
                        sda_drive_low <=
                            (shift_reg[bit_count] == 1'b0);
                        state <= BIT_HIGH;
                    end

                    BIT_HIGH: begin
                        scl <= 1'b1;

                        if (bit_count == 0)
                            state <= ACK_LOW;
                        else begin
                            bit_count <= bit_count - 1'b1;
                            state <= BIT_LOW;
                        end
                    end

                    // Address ACK
                    ACK_LOW: begin
                        scl           <= 1'b0;
                        sda_drive_low <= 1'b0;
                        state         <= ACK_HIGH;
                    end

                    ACK_HIGH: begin
                        scl   <= 1'b1;
                        state <= ACK_SAMPLE;
                    end

                    ACK_SAMPLE: begin
                        if (sda !== 1'b0) begin
                            ack_error <= 1'b1;
                            state <= STOP_LOW;
                        end
                        else begin
                            shift_reg <= write_data;
                            bit_count <= 3'd7;
                            state <= DATA_LOW;
                        end
                    end

                    // Transmit data bits
                    DATA_LOW: begin
                        scl <= 1'b0;
                        sda_drive_low <=
                            (shift_reg[bit_count] == 1'b0);
                        state <= DATA_HIGH;
                    end

                    DATA_HIGH: begin
                        scl <= 1'b1;

                        if (bit_count == 0)
                            state <= DACK_LOW;
                        else begin
                            bit_count <= bit_count - 1'b1;
                            state <= DATA_LOW;
                        end
                    end

                    // Data ACK
                    DACK_LOW: begin
                        scl           <= 1'b0;
                        sda_drive_low <= 1'b0;
                        state         <= DACK_HIGH;
                    end

                    DACK_HIGH: begin
                        scl   <= 1'b1;
                        state <= DACK_SAMPLE;
                    end

                    DACK_SAMPLE: begin
                        if (sda !== 1'b0)
                            ack_error <= 1'b1;

                        state <= STOP_LOW;
                    end

                    // STOP condition
                    STOP_LOW: begin
                        scl           <= 1'b0;
                        sda_drive_low <= 1'b1;
                        state         <= STOP_HIGH;
                    end

                    STOP_HIGH: begin
                        scl           <= 1'b1;
                        sda_drive_low <= 1'b1;
                        state         <= STOP_REL;
                    end

                    STOP_REL: begin
                        scl           <= 1'b1;
                        sda_drive_low <= 1'b0;
                        busy          <= 1'b0;
                        done          <= 1'b1;
                        state         <= IDLE;
                    end

                    default: begin
                        state         <= IDLE;
                        scl           <= 1'b1;
                        sda_drive_low <= 1'b0;
                        busy          <= 1'b0;
                    end

                endcase
            end
        end
    end

endmodule
