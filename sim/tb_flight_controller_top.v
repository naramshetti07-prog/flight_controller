
`timescale 1ns / 1ps

module tb_flight_controller_top;

    // =====================================================
    // CLOCK AND RESET
    // =====================================================

    reg clk;
    reg reset;

    always #10 clk = ~clk;

    // =====================================================
    // SENSOR INPUTS
    // =====================================================

    reg sensor_valid;

    reg signed [15:0] gyro_x, gyro_y, gyro_z;
    reg signed [15:0] accel_x, accel_y, accel_z;

    reg [15:0] altitude_measured;
    reg [15:0] lidar_front;

    // =====================================================
    // MISSION INPUTS
    // =====================================================

    reg system_enable;
    reg start_mission;
    reg takeoff_complete;

    reg left_clear;
    reg right_clear;

    reg delivery_zone;
    reg delivery_complete;
    reg home_reached;
    reg landed;

    reg emergency_request;
    reg battery_low;
    reg heartbeat;

    // =====================================================
    // UART
    // =====================================================

    reg uart_rx_pin;
    wire uart_tx_pin;

    // =====================================================
    // SPI
    // =====================================================

    reg spi_start;
    reg [7:0] spi_tx_data;
    reg spi_miso;

    wire [7:0] spi_rx_data;
    wire spi_mosi;
    wire spi_sclk;
    wire spi_cs_n;
    wire spi_busy;
    wire spi_done;

    // =====================================================
    // I2C
    // =====================================================

    reg i2c_start;
    reg [6:0] i2c_slave_addr;
    reg [7:0] i2c_write_data;

    wire i2c_scl;
    tri1 i2c_sda;

    wire i2c_busy;
    wire i2c_done;
    wire i2c_ack_error;

    // =====================================================
    // OUTPUTS
    // =====================================================

    wire [3:0] motor_pwm_out;
    wire servo_pwm_out;

    wire failsafe_active;
    wire watchdog_expired;
    wire system_reset_request;
    wire [3:0] navigation_state;

    // =====================================================
    // DUT
    // =====================================================

    flight_controller_top #(
        .CLK_FREQ(50000000),
        .BAUD_RATE(115200),
        .WATCHDOG_TIMEOUT(1000)
    ) dut (
        .clk(clk),
        .reset(reset),

        .sensor_valid(sensor_valid),

        .gyro_x(gyro_x),
        .gyro_y(gyro_y),
        .gyro_z(gyro_z),

        .accel_x(accel_x),
        .accel_y(accel_y),
        .accel_z(accel_z),

        .altitude_measured(altitude_measured),
        .lidar_front(lidar_front),

        .system_enable(system_enable),
        .start_mission(start_mission),
        .takeoff_complete(takeoff_complete),

        .left_clear(left_clear),
        .right_clear(right_clear),

        .delivery_zone(delivery_zone),
        .delivery_complete(delivery_complete),
        .home_reached(home_reached),
        .landed(landed),

        .emergency_request(emergency_request),
        .battery_low(battery_low),
        .heartbeat(heartbeat),

        .uart_rx_pin(uart_rx_pin),
        .uart_tx_pin(uart_tx_pin),

        .spi_start(spi_start),
        .spi_tx_data(spi_tx_data),
        .spi_miso(spi_miso),

        .spi_rx_data(spi_rx_data),
        .spi_mosi(spi_mosi),
        .spi_sclk(spi_sclk),
        .spi_cs_n(spi_cs_n),
        .spi_busy(spi_busy),
        .spi_done(spi_done),

        .i2c_start(i2c_start),
        .i2c_slave_addr(i2c_slave_addr),
        .i2c_write_data(i2c_write_data),

        .i2c_scl(i2c_scl),
        .i2c_sda(i2c_sda),
        .i2c_busy(i2c_busy),
        .i2c_done(i2c_done),
        .i2c_ack_error(i2c_ack_error),

        .motor_pwm_out(motor_pwm_out),
        .servo_pwm_out(servo_pwm_out),

        .failsafe_active(failsafe_active),
        .watchdog_expired(watchdog_expired),
        .system_reset_request(system_reset_request),
        .navigation_state(navigation_state)
    );

    // =====================================================
    // TEST COUNTERS
    // =====================================================

    integer tests;
    integer errors;

    task check;
        input condition;
        input [8*100-1:0] message;

        begin
            tests = tests + 1;

            if (condition === 1'b1) begin
                $display("PASS: %0s", message);
            end
            else begin
                errors = errors + 1;
                $display("FAIL: %0s", message);
            end
        end
    endtask

    // =====================================================
    // SENSOR SETTLING TASK
    // =====================================================

    task wait_sensor_update;
        begin
            repeat (4) @(posedge clk);
            #1;
        end
    endtask

    // =====================================================
    // RESET TASK
    // =====================================================

    task reset_dut;
        begin
            reset = 1;
            repeat (5) @(posedge clk);
            #1;

            reset = 0;
            repeat (5) @(posedge clk);
            #1;
        end
    endtask

    // =====================================================
    // MAIN TEST
    // =====================================================

    initial begin

        clk = 0;
        reset = 1;

        sensor_valid = 1;

        gyro_x = 0;
        gyro_y = 0;
        gyro_z = 0;

        accel_x = 0;
        accel_y = 0;
        accel_z = 1000;

        altitude_measured = 120;
        lidar_front = 300;

        system_enable = 0;
        start_mission = 0;
        takeoff_complete = 0;

        left_clear = 1;
        right_clear = 1;

        delivery_zone = 0;
        delivery_complete = 0;
        home_reached = 0;
        landed = 0;

        emergency_request = 0;
        battery_low = 0;
        heartbeat = 1;

        uart_rx_pin = 1;

        spi_start = 0;
        spi_tx_data = 8'hA5;
        spi_miso = 0;

        i2c_start = 0;
        i2c_slave_addr = 7'h42;
        i2c_write_data = 8'hA5;

        tests = 0;
        errors = 0;

        $display("");
        $display("========================================");
        $display(" FLIGHT CONTROLLER INTEGRATION TEST");
        $display("========================================");

        // =================================================
        // TEST 1: RESET
        // =================================================

        repeat (5) @(posedge clk);
        #1;

        check(navigation_state == 4'd0,
              "Navigation initializes to IDLE");

        check(failsafe_active == 1'b1,
              "Failsafe active during reset");

        check(motor_pwm_out == 4'b0000,
              "Motor PWM disabled during reset");

        check(spi_cs_n == 1'b1,
              "SPI chip select inactive during reset");

        reset = 0;

        wait_sensor_update();

        check(dut.data_ready == 1'b1,
              "Sensor interface accepts valid data");

        check(dut.fusion_valid == 1'b1,
              "Sensor fusion valid");

        check(failsafe_active == 1'b0,
              "Failsafe clears after valid sensor capture");

        // =================================================
        // TEST 2: NORMAL OBSTACLE DETECTION
        // =================================================

        lidar_front = 300;
        wait_sensor_update();

        check(dut.path_clear == 1'b1,
              "Clear path detected");

        check(dut.obstacle_detected == 1'b0,
              "No warning obstacle in clear path");

        // =================================================
        // TEST 3: TAKEOFF
        // =================================================

        system_enable = 1;
        start_mission = 1;

        @(posedge clk);
        #1;

        start_mission = 0;

        check(navigation_state == 4'd1,
              "Navigation enters TAKEOFF");

        takeoff_complete = 1;

        @(posedge clk);
        #1;

        takeoff_complete = 0;

        check(navigation_state == 4'd2,
              "Navigation enters CRUISE");

        // =================================================
        // TEST 4: WARNING OBSTACLE
        // =================================================

        lidar_front = 100;
        wait_sensor_update();

        check(dut.obstacle_detected == 1'b1,
              "Warning obstacle detected");

        check(dut.path_clear == 1'b0,
              "Path marked blocked");

        // =================================================
        // TEST 5: CRITICAL OBSTACLE
        // =================================================

        lidar_front = 30;
        wait_sensor_update();

        check(dut.critical_obstacle == 1'b1,
              "Critical obstacle detected");

        check(failsafe_active == 1'b1,
              "Critical obstacle activates failsafe");

        check(motor_pwm_out == 4'b0000,
              "Critical obstacle disables motor PWM");

        // Clear obstacle
        lidar_front = 300;
        wait_sensor_update();

        check(dut.critical_obstacle == 1'b0,
              "Critical obstacle condition clears");

        check(failsafe_active == 1'b0,
              "Failsafe clears after obstacle clears");

        // =================================================
        // TEST 6: SENSOR FAILURE
        // =================================================

      
        // =================================================
        // TEST 6: SENSOR FAILURE
        // =================================================

        sensor_valid = 0;
        wait_sensor_update();

        check(dut.sensor_fault == 1'b1,
              "Sensor failure detected");

        check(failsafe_active == 1'b1,
              "Sensor failure activates failsafe");

        // Restore valid sensor inputs BEFORE reset.
        sensor_valid = 1;
        lidar_front = 300;
        altitude_measured = 120;

        reset_dut();

        wait_sensor_update();

        check(dut.sensor_fault == 1'b0,
              "Sensor fault cleared by reset");

        check(failsafe_active == 1'b0,
              "Failsafe clears after sensor recovery");

        // =================================================
        // TEST 7: NAVIGATION TAKEOFF AGAIN
        // =================================================

        system_enable = 1;
        start_mission = 1;

        @(posedge clk);
        #1;

        start_mission = 0;

        check(navigation_state == 4'd1,
              "Second mission enters TAKEOFF");

        takeoff_complete = 1;

        @(posedge clk);
        #1;

        takeoff_complete = 0;

        check(navigation_state == 4'd2,
              "Second mission enters CRUISE");

        // =================================================
        // TEST 8: LEFT OBSTACLE AVOIDANCE
        // =================================================

        lidar_front = 100;
        left_clear = 1;
        right_clear = 1;

        wait_sensor_update();

        @(posedge clk);
        #1;

        check(navigation_state == 4'd3,
              "Navigation selects AVOID_LEFT");

        // Restore clear path
        lidar_front = 300;
        wait_sensor_update();

        @(posedge clk);
        #1;

        check(navigation_state == 4'd2,
              "Navigation returns to CRUISE");

        // =================================================
        // TEST 9: DELIVERY
        // =================================================

        delivery_zone = 1;

        @(posedge clk);
        #1;

        delivery_zone = 0;

        check(navigation_state == 4'd5,
              "Navigation enters DELIVERY");

        delivery_complete = 1;

        @(posedge clk);
        #1;

        delivery_complete = 0;

        check(navigation_state == 4'd6,
              "Navigation enters RETURN");

        // =================================================
        // TEST 10: RETURN AND LANDING
        // =================================================

        home_reached = 1;

        @(posedge clk);
        #1;

        home_reached = 0;

        check(navigation_state == 4'd7,
              "Navigation enters LAND");

        landed = 1;

        @(posedge clk);
        #1;

        landed = 0;

        check(navigation_state == 4'd0,
              "Navigation returns to IDLE after landing");

        // =================================================
        // TEST 11: EMERGENCY
        // =================================================

        emergency_request = 1;

        @(posedge clk);
        #1;

        emergency_request = 0;

        check(navigation_state == 4'd8,
              "Emergency enters EMERGENCY state");

        check(failsafe_active == 1'b1,
              "Emergency activates failsafe");

        check(motor_pwm_out == 4'b0000,
              "Emergency disables motor PWM");

        reset_dut();

        // =================================================
        // TEST 12: LOW BATTERY
        // =================================================

        system_enable = 1;
        battery_low = 1;

        #1;

        check(failsafe_active == 1'b1,
              "Low battery activates failsafe");

        check(motor_pwm_out == 4'b0000,
              "Low battery disables motor PWM");

        battery_low = 0;

        #1;

        check(failsafe_active == 1'b0,
              "Failsafe clears when battery condition recovers");

        // =================================================
        // TEST 13: WATCHDOG
        // =================================================

        heartbeat = 0;

        repeat (1010) @(posedge clk);
        #1;

        check(watchdog_expired == 1'b1,
              "Watchdog expires without heartbeat");

        check(system_reset_request == 1'b1,
              "Watchdog asserts reset request");

        check(failsafe_active == 1'b1,
              "Watchdog expiry activates failsafe");

        // =================================================
        // TEST 14: SPI START
        // =================================================

        reset_dut();

        spi_start = 1;

        @(posedge clk);
        #1;

        spi_start = 0;

        check(spi_busy == 1'b1,
              "SPI transfer starts");

        // =================================================
        // TEST 15: I2C START
        // =================================================

        i2c_start = 1;

        @(posedge clk);
        #1;

        i2c_start = 0;

        check(i2c_busy == 1'b1,
              "I2C transfer starts");

        // =================================================
        // FINAL RESULTS
        // =================================================

        $display("");
        $display("========================================");
        $display(" FLIGHT CONTROLLER TEST RESULTS");
        $display("========================================");

        $display("TOTAL TESTS = %0d", tests);
        $display("ERRORS      = %0d", errors);

        if (errors == 0) begin
            $display("FLIGHT CONTROLLER TOP TEST PASS");
            $display("ALL TESTS PASSED");
        end
        else begin
            $display("FLIGHT CONTROLLER TOP TEST FAIL");
        end

        $display("========================================");

        $finish;

    end

endmodule
