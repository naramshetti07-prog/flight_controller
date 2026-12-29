
`timescale 1ns / 1ps

module tb_pid_controller;

    reg clk;
    reg reset;
    reg enable;

    reg signed [15:0] setpoint;
    reg signed [15:0] measured_value;

    reg signed [7:0] kp;
    reg signed [7:0] ki;
    reg signed [7:0] kd;

    wire signed [15:0] control_output;

    pid_controller uut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .setpoint(setpoint),
        .measured_value(measured_value),
        .kp(kp),
        .ki(ki),
        .kd(kd),
        .control_output(control_output)
    );

    // 50 MHz clock
    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    initial begin

        $monitor(
            "Time=%0t | Setpoint=%d | Measured=%d | Output=%d",
            $time, setpoint, measured_value, control_output
        );

        reset = 1;
        enable = 0;

        setpoint = 16'sd100;
        measured_value = 16'sd0;

        kp = 8'sd2;
        ki = 8'sd1;
        kd = 8'sd0;

        #25;
        reset = 0;
        enable = 1;

        // Test 1: Positive error
        repeat (5)
            @(posedge clk);

        @(negedge clk);
        // Test 2: Change measured value
        measured_value = 16'sd200;

        repeat (3)
            @(posedge clk);

        @(negedge clk);
        // Test 3: Test output saturation
        measured_value = -16'sd30000;
        setpoint = 16'sd30000;
        kp = 8'sd10;
        ki = 8'sd0;
        kd = 8'sd0;

        repeat (2)
            @(posedge clk);

        @(negedge clk);
        enable = 0;

        #30;
        $finish;

    end

endmodule
