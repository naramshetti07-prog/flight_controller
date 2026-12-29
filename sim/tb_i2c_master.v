
`timescale 1ns / 1ps

module tb_i2c_master;

    reg clk;
    reg reset;
    reg start;

    reg [6:0] slave_addr;
    reg [7:0] write_data;

    wire scl;
    tri1 sda;

    wire busy;
    wire done;
    wire ack_error;

    // Simulated slave
    reg slave_drive_low;
    reg transaction_active;
    integer bit_count;

    assign sda = slave_drive_low ? 1'b0 : 1'bz;

    // DUT
    i2c_master #(
        .CLK_DIV(4)
    ) uut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .slave_addr(slave_addr),
        .write_data(write_data),
        .scl(scl),
        .sda(sda),
        .busy(busy),
        .done(done),
        .ack_error(ack_error)
    );

    // 100 MHz clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Initialize simulated slave
    initial begin
        slave_drive_low = 1'b0;
        transaction_active = 1'b0;
        bit_count = 0;
    end

    // State-driven simulated slave ACK
    always @(negedge clk) begin
        if (reset) begin
            slave_drive_low = 1'b0;
            transaction_active = 1'b0;
            bit_count = 0;
        end
        else begin
            // Address ACK
            if (uut.state == 4'd5) begin
                slave_drive_low = 1'b1;
                transaction_active = 1'b1;
            end

            // Release address ACK
            else if (uut.state == 4'd8) begin
                slave_drive_low = 1'b0;
            end

            // Data ACK
            else if (uut.state == 4'd10) begin
                slave_drive_low = 1'b1;
            end

            // Release data ACK
            else if (uut.state == 4'd13) begin
                slave_drive_low = 1'b0;
            end

            // Transaction completed
            else if (done) begin
                slave_drive_low = 1'b0;
                transaction_active = 1'b0;
            end
        end
    end

    // Monitor - separate initial block
    initial begin
        $monitor(
            "TIME=%0t STATE=%0d SCL=%b SDA=%b SLAVE_DRIVE=%b ACK_ERROR=%b BUSY=%b",
            $time, uut.state, scl, sda,
            slave_drive_low, ack_error, busy
        );
    end

    // Main test
    initial begin
        reset = 1;
        start = 0;

        slave_addr = 7'h42;
        write_data = 8'hA5;

        #30;
        reset = 0;

        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        wait(done == 1'b1);
        #20;

        if ((ack_error == 0) && (busy == 0)) begin
            $display("--------------------------------");
            $display("I2C WRITE PASS");
            $display("Address = 0x42");
            $display("Data    = 0xA5");
            $display("ACK     = RECEIVED");
            $display("--------------------------------");
        end
        else begin
            $display("--------------------------------");
            $display("I2C WRITE FAIL");
            $display("ACK_ERROR = %b", ack_error);
            $display("--------------------------------");
        end

        #50;
        $finish;
    end

    // Timeout protection
    initial begin
        #100000;
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule
