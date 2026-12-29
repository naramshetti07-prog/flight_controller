
`timescale 1ns / 1ps

module tb_servo_controller;

    reg clk;
    reg reset;
    reg enable;

    reg [7:0] servo_angle;

    wire servo_pwm;

    servo_controller #(
        .PERIOD_CYCLES(1000),
        .MIN_PULSE_TICKS(50),
        .MAX_PULSE_TICKS(100)
    ) uut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .servo_angle(servo_angle),
        .servo_pwm(servo_pwm)
    );

    // 50 MHz clock
    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    initial begin

        $monitor(
            "Time=%0t | Angle=%d | PWM=%b",
            $time, servo_angle, servo_pwm
        );

        reset = 1;
        enable = 0;
        servo_angle = 8'd0;

        #40;
        reset = 0;
        enable = 1;

        // Test 1: Servo at 0 degrees
        servo_angle = 8'd0;
        repeat (1100)
            @(posedge clk);

        // Test 2: Servo at 90 degrees
        @(negedge clk);
        servo_angle = 8'd90;

        repeat (1100)
            @(posedge clk);

        // Test 3: Servo at 180 degrees
        @(negedge clk);
        servo_angle = 8'd180;

        repeat (1100)
            @(posedge clk);

        // Test 4: Invalid angle, should clamp to 180
        @(negedge clk);
        servo_angle = 8'd200;

        repeat (1100)
            @(posedge clk);

        // Disable servo
        @(negedge clk);
        enable = 0;

        #40;
        $finish;

    end

endmodule
