`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 07:40:41 PM
// Design Name: 
// Module Name: tb_register_bank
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


`timescale 1ns / 1ps

module tb_register_bank;

    reg clk;
    reg reset;

    reg wr_en;
    reg [7:0] wr_addr;
    reg [15:0] wr_data;

    reg [7:0] rd_addr;
    wire [15:0] rd_data;

    wire [15:0] control_reg;
    wire [15:0] target_altitude;
    wire signed [15:0] roll_setpoint;
    wire signed [15:0] pitch_setpoint;
    wire signed [15:0] yaw_setpoint;
    wire [15:0] throttle_cmd;
    wire [15:0] obstacle_warning_threshold;
    wire [15:0] obstacle_critical_threshold;
    wire [15:0] servo_cmd;

    reg [15:0] status_in;
    reg [15:0] altitude_measured;

    reg signed [15:0] gyro_x;
    reg signed [15:0] gyro_y;
    reg signed [15:0] gyro_z;

    reg signed [15:0] accel_x;
    reg signed [15:0] accel_y;
    reg signed [15:0] accel_z;

    reg [15:0] lidar_front;
    reg [15:0] fault_status;

    reg [15:0] motor1_cmd;
    reg [15:0] motor2_cmd;
    reg [15:0] motor3_cmd;
    reg [15:0] motor4_cmd;

    integer test_count;
    integer error_count;

    register_bank uut (
        .clk(clk),
        .reset(reset),

        .wr_en(wr_en),
        .wr_addr(wr_addr),
        .wr_data(wr_data),

        .rd_addr(rd_addr),
        .rd_data(rd_data),

        .control_reg(control_reg),
        .target_altitude(target_altitude),
        .roll_setpoint(roll_setpoint),
        .pitch_setpoint(pitch_setpoint),
        .yaw_setpoint(yaw_setpoint),
        .throttle_cmd(throttle_cmd),
        .obstacle_warning_threshold(obstacle_warning_threshold),
        .obstacle_critical_threshold(obstacle_critical_threshold),
        .servo_cmd(servo_cmd),

        .status_in(status_in),
        .altitude_measured(altitude_measured),

        .gyro_x(gyro_x),
        .gyro_y(gyro_y),
        .gyro_z(gyro_z),

        .accel_x(accel_x),
        .accel_y(accel_y),
        .accel_z(accel_z),

        .lidar_front(lidar_front),
        .fault_status(fault_status),

        .motor1_cmd(motor1_cmd),
        .motor2_cmd(motor2_cmd),
        .motor3_cmd(motor3_cmd),
        .motor4_cmd(motor4_cmd)
    );

    // 100 MHz clock
    always #5 clk = ~clk;

    // Write register task
    task write_reg;
        input [7:0] address;
        input [15:0] data;
        begin
            @(negedge clk);
            wr_en = 1'b1;
            wr_addr = address;
            wr_data = data;

            @(negedge clk);
            wr_en = 1'b0;
            wr_addr = 8'h00;
            wr_data = 16'h0000;
        end
    endtask

    // Read and compare register task
    task check_read;
        input [7:0] address;
        input [15:0] expected;
        begin
            rd_addr = address;
            #1;
            test_count = test_count + 1;

            if (rd_data !== expected) begin
                $display("FAIL: Address=%h Expected=%h Actual=%h",
                         address, expected, rd_data);
                error_count = error_count + 1;
            end
            else begin
                $display("PASS: Address=%h Data=%h",
                         address, rd_data);
            end
        end
    endtask

    initial begin

        clk = 0;
        reset = 1;

        wr_en = 0;
        wr_addr = 0;
        wr_data = 0;
        rd_addr = 0;

        status_in = 16'h0003;
        altitude_measured = 16'h0120;

        gyro_x = -16'sd10;
        gyro_y = 16'sd20;
        gyro_z = -16'sd30;

        accel_x = 16'sd100;
        accel_y = -16'sd200;
        accel_z = 16'sd300;

        lidar_front = 16'd250;
        fault_status = 16'h0005;

        motor1_cmd = 16'd1000;
        motor2_cmd = 16'd1100;
        motor3_cmd = 16'd1200;
        motor4_cmd = 16'd1300;

        test_count = 0;
        error_count = 0;

        $display("----------------------------------");
        $display("REGISTER BANK TEST START");
        $display("----------------------------------");

        // Reset
        repeat (3) @(negedge clk);
        reset = 0;
        #1;

        // Test 1: Reset values
        $display("\nTEST 1: RESET VALUES");

        check_read(8'h00, 16'h0000);
        check_read(8'h02, 16'h0000);
        check_read(8'h0C, 16'd150);
        check_read(8'h0E, 16'd50);
        check_read(8'h10, 16'h0000);

        // Test 2: Configuration register writes
        $display("\nTEST 2: CONFIGURATION WRITES");

        write_reg(8'h00, 16'h0001);
        write_reg(8'h02, 16'h01F4);
        write_reg(8'h04, 16'hFFF6);
        write_reg(8'h06, 16'h000A);
        write_reg(8'h08, 16'hFFEC);
        write_reg(8'h0A, 16'h03E8);
        write_reg(8'h0C, 16'h00C8);
        write_reg(8'h0E, 16'h0032);
        write_reg(8'h10, 16'h0080);

        check_read(8'h00, 16'h0001);
        check_read(8'h02, 16'h01F4);
        check_read(8'h04, 16'hFFF6);
        check_read(8'h06, 16'h000A);
        check_read(8'h08, 16'hFFEC);
        check_read(8'h0A, 16'h03E8);
        check_read(8'h0C, 16'h00C8);
        check_read(8'h0E, 16'h0032);
        check_read(8'h10, 16'h0080);

        // Test 3: Flight status and sensor readback
        $display("\nTEST 3: SENSOR AND STATUS READS");

        check_read(8'h12, 16'h0003);
        check_read(8'h14, 16'h0120);

        check_read(8'h16, 16'hFFF6);
        check_read(8'h18, 16'h0014);
        check_read(8'h1A, 16'hFFE2);

        check_read(8'h1C, 16'h0064);
        check_read(8'h1E, 16'hFF38);
        check_read(8'h20, 16'h012C);

        check_read(8'h22, 16'h00FA);
        check_read(8'h24, 16'h0005);

        // Test 4: Motor feedback
        $display("\nTEST 4: MOTOR FEEDBACK");

        check_read(8'h26, 16'd1000);
        check_read(8'h28, 16'd1100);
        check_read(8'h2A, 16'd1200);
        check_read(8'h2C, 16'd1300);

        // Test 5: Read-only protection
        $display("\nTEST 5: READ-ONLY PROTECTION");

        write_reg(8'h12, 16'hFFFF);
        write_reg(8'h14, 16'hFFFF);
        write_reg(8'h24, 16'hFFFF);

        check_read(8'h12, 16'h0003);
        check_read(8'h14, 16'h0120);
        check_read(8'h24, 16'h0005);

        // Test 6: Invalid address
        $display("\nTEST 6: INVALID ADDRESS");

        check_read(8'h30, 16'h0000);
        check_read(8'hFF, 16'h0000);

        // Test 7: Reset restores configuration
        $display("\nTEST 7: RESET RESTORATION");

        @(negedge clk);
        reset = 1;

        @(negedge clk);
        reset = 0;
        #1;

        check_read(8'h00, 16'h0000);
        check_read(8'h02, 16'h0000);
        check_read(8'h04, 16'h0000);
        check_read(8'h0C, 16'd150);
        check_read(8'h0E, 16'd50);
        check_read(8'h10, 16'h0000);

        // Final result
        $display("\n----------------------------------");
        $display("TOTAL TESTS = %0d", test_count);
        $display("ERRORS      = %0d", error_count);

        if (error_count == 0) begin
            $display("REGISTER BANK TEST PASS");
            $display("ALL TESTS PASSED");
        end
        else begin
            $display("REGISTER BANK TEST FAILED");
        end

        $display("----------------------------------");

        $finish;
    end

endmodule

