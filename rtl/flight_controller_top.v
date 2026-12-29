
`timescale 1ns / 1ps

module flight_controller_top #(
    parameter CLK_FREQ = 50000000,
    parameter BAUD_RATE = 115200,
    parameter WATCHDOG_TIMEOUT = 50000000
)(
    input wire clk,
    input wire reset,

    // Raw sensor inputs
    input wire sensor_valid,
    input wire signed [15:0] gyro_x,
    input wire signed [15:0] gyro_y,
    input wire signed [15:0] gyro_z,
    input wire signed [15:0] accel_x,
    input wire signed [15:0] accel_y,
    input wire signed [15:0] accel_z,
    input wire [15:0] altitude_measured,
    input wire [15:0] lidar_front,

    // Mission inputs
    input wire system_enable,
    input wire start_mission,
    input wire takeoff_complete,
    input wire left_clear,
    input wire right_clear,
    input wire delivery_zone,
    input wire delivery_complete,
    input wire home_reached,
    input wire landed,
    input wire emergency_request,
    input wire battery_low,
    input wire heartbeat,

    // UART interface
    input wire uart_rx_pin,
    output wire uart_tx_pin,

    // SPI master interface
    input wire spi_start,
    input wire [7:0] spi_tx_data,
    input wire spi_miso,
    output wire [7:0] spi_rx_data,
    output wire spi_mosi,
    output wire spi_sclk,
    output wire spi_cs_n,
    output wire spi_busy,
    output wire spi_done,

    // I2C master interface
    input wire i2c_start,
    input wire [6:0] i2c_slave_addr,
    input wire [7:0] i2c_write_data,
    output wire i2c_scl,
    inout wire i2c_sda,
    output wire i2c_busy,
    output wire i2c_done,
    output wire i2c_ack_error,

    // Actuator outputs
    output wire [3:0] motor_pwm_out,
    output wire servo_pwm_out,

    // Status outputs
    output wire failsafe_active,
    output wire watchdog_expired,
    output wire system_reset_request,
    output wire [3:0] navigation_state
);

    // =================================================
    // 1. INTERNAL SIGNALS
    // =================================================

    wire fusion_valid;
    wire data_ready;
    wire sensor_fault;

    wire signed [15:0] roll_estimate;
    wire signed [15:0] pitch_estimate;
    wire signed [15:0] yaw_estimate;

    wire [15:0] lidar_value;

    wire path_clear;
    wire obstacle_detected;
    wire critical_obstacle;

    wire takeoff_cmd;
    wire forward_cmd;
    wire avoid_left_cmd;
    wire avoid_right_cmd;
    wire delivery_cmd;
    wire return_cmd;
    wire land_cmd;
    wire emergency_mode;

    wire [15:0] control_reg;
    wire [15:0] target_altitude;
    wire signed [15:0] roll_setpoint;
    wire signed [15:0] pitch_setpoint;
    wire signed [15:0] yaw_setpoint;
    wire [15:0] throttle_cmd;
    wire [15:0] warning_threshold;
    wire [15:0] critical_threshold;
    wire [15:0] servo_cmd;

    wire [15:0] status_value;
    wire [15:0] fault_status;

    wire reg_wr_en;
    wire [7:0] reg_wr_addr;
    wire [15:0] reg_wr_data;
    wire [7:0] reg_rd_addr;
    wire [15:0] reg_rd_data;
    wire uart_busy;

    wire [15:0] roll_output;
    wire [15:0] pitch_output;
    wire [15:0] yaw_output;
    wire [15:0] altitude_output;

    wire [15:0] motor1_command;
    wire [15:0] motor2_command;
    wire [15:0] motor3_command;
    wire [15:0] motor4_command;

    wire motor_enable;
    wire payload_release_enable;

    wire watchdog_enable;
    wire attitude_enable;

    wire signed [17:0] throttle_sum;
    wire [15:0] corrected_throttle;

    // Fixed initial PID gains.
    // These are starting simulation values, not tuned flight gains.
    localparam signed [7:0] KP_ROLL  = 8'sd2;
    localparam signed [7:0] KI_ROLL  = 8'sd0;
    localparam signed [7:0] KD_ROLL  = 8'sd1;

    localparam signed [7:0] KP_PITCH = 8'sd2;
    localparam signed [7:0] KI_PITCH = 8'sd0;
    localparam signed [7:0] KD_PITCH = 8'sd1;

    localparam signed [7:0] KP_YAW   = 8'sd2;
    localparam signed [7:0] KI_YAW   = 8'sd0;
    localparam signed [7:0] KD_YAW   = 8'sd1;

    localparam signed [7:0] KP_ALT   = 8'sd2;
    localparam signed [7:0] KI_ALT   = 8'sd0;
    localparam signed [7:0] KD_ALT   = 8'sd1;


    // =================================================
    // 2. SENSOR FUSION AND SENSOR INTERFACE
    // =================================================

    sensor_chain sensor_chain_inst (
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

        .roll_estimate(roll_estimate),
        .pitch_estimate(pitch_estimate),
        .yaw_estimate(yaw_estimate),

        .gyro_x_out(),
        .gyro_y_out(),
        .gyro_z_out(),

        .accel_x_out(),
        .accel_y_out(),
        .accel_z_out(),

        .roll_out(),
        .pitch_out(),
        .yaw_out(),

        .altitude_out(),
        .lidar_out(lidar_value),

        .fusion_valid(fusion_valid),
        .data_ready(data_ready),
        .sensor_fault(sensor_fault)
    );


    // =================================================
    // 3. OBSTACLE DETECTION
    // =================================================

    obstacle_detector obstacle_detector_inst (
        .distance_cm(lidar_value),
        .sensor_valid(data_ready),

        .path_clear(path_clear),
        .obstacle_detected(obstacle_detected),
        .critical_obstacle(critical_obstacle)
    );


    // =================================================
    // 4. WATCHDOG TIMER
    // =================================================

    assign watchdog_enable = system_enable;

    watchdog_timer #(
        .TIMEOUT_CYCLES(WATCHDOG_TIMEOUT)
    ) watchdog_inst (
        .clk(clk),
        .reset(reset),
        .enable(watchdog_enable),
        .heartbeat(heartbeat),

        .watchdog_expired(watchdog_expired),
        .system_reset_request(system_reset_request)
    );


    // =================================================
    // 5. NAVIGATION FSM
    // =================================================

    navigation_fsm navigation_inst (
        .clk(clk),
        .reset(reset),

        .start_mission(start_mission),
        .takeoff_complete(takeoff_complete),

        .front_clear(path_clear),
        .left_clear(left_clear),
        .right_clear(right_clear),

        .delivery_zone(delivery_zone),
        .delivery_complete(delivery_complete),
        .home_reached(home_reached),
        .landed(landed),

        .emergency_request(
            emergency_request | watchdog_expired
        ),

        .takeoff_cmd(takeoff_cmd),
        .forward_cmd(forward_cmd),
        .avoid_left_cmd(avoid_left_cmd),
        .avoid_right_cmd(avoid_right_cmd),
        .delivery_cmd(delivery_cmd),
        .return_cmd(return_cmd),
        .land_cmd(land_cmd),
        .emergency_mode(emergency_mode),

        .state(navigation_state)
    );


    // =================================================
    // 6. FAILSAFE CONTROLLER
    // =================================================

    failsafe_controller failsafe_inst (
        .reset(reset),
        .system_enable(system_enable),

        .emergency_command(
            emergency_request | watchdog_expired
        ),

        .critical_obstacle(critical_obstacle),
        .sensor_valid(data_ready && !sensor_fault),
        .battery_low(battery_low),

        .failsafe_active(failsafe_active),
        .motor_enable(motor_enable),
        .payload_release_enable(payload_release_enable)
    );


    // =================================================
    // 7. ATTITUDE CONTROLLER
    // =================================================

    assign attitude_enable =
        motor_enable &&
        !failsafe_active &&
        (forward_cmd || avoid_left_cmd || avoid_right_cmd);

    attitude_controller attitude_inst (
        .clk(clk),
        .reset(reset),
        .enable(attitude_enable),

        .roll_setpoint(roll_setpoint),
        .pitch_setpoint(pitch_setpoint),
        .yaw_setpoint(yaw_setpoint),

        .roll_measured(roll_estimate),
        .pitch_measured(pitch_estimate),
        .yaw_measured(yaw_estimate),

        .kp_roll(KP_ROLL),
        .ki_roll(KI_ROLL),
        .kd_roll(KD_ROLL),

        .kp_pitch(KP_PITCH),
        .ki_pitch(KI_PITCH),
        .kd_pitch(KD_PITCH),

        .kp_yaw(KP_YAW),
        .ki_yaw(KI_YAW),
        .kd_yaw(KD_YAW),

        .roll_output(roll_output),
        .pitch_output(pitch_output),
        .yaw_output(yaw_output)
    );


    // =================================================
    // 8. ALTITUDE CONTROLLER
    // =================================================

    altitude_controller altitude_inst (
        .clk(clk),
        .reset(reset),
        .enable(motor_enable && !failsafe_active),

        .target_altitude(target_altitude),
        .measured_altitude(altitude_measured),

        .kp(KP_ALT),
        .ki(KI_ALT),
        .kd(KD_ALT),

        .altitude_output(altitude_output)
    );


    // =================================================
    // 9. THROTTLE CORRECTION
    // =================================================

    assign throttle_sum =
        $signed({2'b00, throttle_cmd}) +
        $signed({{2{altitude_output[15]}}, altitude_output});

    assign corrected_throttle =
        (throttle_sum < 0) ? 16'd0 :
        (throttle_sum > 18'sd65535) ? 16'hFFFF :
        throttle_sum[15:0];


    // =================================================
    // 10. QUADCOPTER MIXER
    // =================================================

    quad_mixerv mixer_inst (
        .throttle(corrected_throttle),

        .roll_correction(roll_output),
        .pitch_correction(pitch_output),
        .yaw_correction(yaw_output),

        .motor1(motor1_command),
        .motor2(motor2_command),
        .motor3(motor3_command),
        .motor4(motor4_command)
    );


    // =================================================
    // 11. MOTOR PWM
    // =================================================

    motor_pwm motor_pwm_inst (
        .clk(clk),
        .reset(reset),
        .enable(motor_enable && !failsafe_active),

        .motor1_command(motor1_command),
        .motor2_command(motor2_command),
        .motor3_command(motor3_command),
        .motor4_command(motor4_command),

        .pwm_out(motor_pwm_out)
    );


    // =================================================
    // 12. SERVO CONTROLLER
    // =================================================

    servo_controller servo_inst (
        .clk(clk),
        .reset(reset),

        .enable(
            payload_release_enable &&
            delivery_cmd &&
            !failsafe_active
        ),

        .servo_angle(servo_cmd[7:0]),
        .servo_pwm(servo_pwm_out)
    );


    // =================================================
    // 13. REGISTER BANK
    // =================================================

    assign status_value = {
        7'b0,
        sensor_fault,
        watchdog_expired,
        failsafe_active,
        emergency_mode,
        critical_obstacle,
        obstacle_detected,
        path_clear,
        motor_enable
    };

    assign fault_status = {
        12'b0,
        battery_low,
        sensor_fault,
        watchdog_expired,
        failsafe_active
    };

    register_bank register_bank_inst (
        .clk(clk),
        .reset(reset),

        .wr_en(reg_wr_en),
        .wr_addr(reg_wr_addr),
        .wr_data(reg_wr_data),

        .rd_addr(reg_rd_addr),
        .rd_data(reg_rd_data),

        .control_reg(control_reg),
        .target_altitude(target_altitude),

        .roll_setpoint(roll_setpoint),
        .pitch_setpoint(pitch_setpoint),
        .yaw_setpoint(yaw_setpoint),

        .throttle_cmd(throttle_cmd),

        .obstacle_warning_threshold(warning_threshold),
        .obstacle_critical_threshold(critical_threshold),

        .servo_cmd(servo_cmd),

        .status_in(status_value),
        .altitude_measured(altitude_measured),

        .gyro_x(gyro_x),
        .gyro_y(gyro_y),
        .gyro_z(gyro_z),

        .accel_x(accel_x),
        .accel_y(accel_y),
        .accel_z(accel_z),

        .lidar_front(lidar_value),
        .fault_status(fault_status),

        .motor1_cmd(motor1_command),
        .motor2_cmd(motor2_command),
        .motor3_cmd(motor3_command),
        .motor4_cmd(motor4_command)
    );


    // =================================================
    // 14. UART REGISTER INTERFACE
    // =================================================

    uart_register_interface #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) uart_interface_inst (
        .clk(clk),
        .reset(reset),

        .uart_rx_pin(uart_rx_pin),
        .uart_tx_pin(uart_tx_pin),

        .reg_wr_en(reg_wr_en),
        .reg_wr_addr(reg_wr_addr),
        .reg_wr_data(reg_wr_data),

        .reg_rd_addr(reg_rd_addr),
        .reg_rd_data(reg_rd_data),

        .busy(uart_busy)
    );


    // =================================================
    // 15. SPI MASTER
    // =================================================

    spi_master spi_inst (
        .clk(clk),
        .reset(reset),

        .start(spi_start),
        .tx_data(spi_tx_data),
        .miso(spi_miso),

        .rx_data(spi_rx_data),
        .mosi(spi_mosi),
        .sclk(spi_sclk),
        .cs_n(spi_cs_n),

        .busy(spi_busy),
        .done(spi_done)
    );


    // =================================================
    // 16. I2C MASTER
    // =================================================

    i2c_master i2c_inst (
        .clk(clk),
        .reset(reset),

        .start(i2c_start),
        .slave_addr(i2c_slave_addr),
        .write_data(i2c_write_data),

        .scl(i2c_scl),
        .sda(i2c_sda),

        .busy(i2c_busy),
        .done(i2c_done),
        .ack_error(i2c_ack_error)
    );

endmodule
