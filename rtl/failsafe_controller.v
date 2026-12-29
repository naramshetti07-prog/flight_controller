
module failsafe_controller (
    input reset,
    input system_enable,

    input emergency_command,
    input critical_obstacle,
    input sensor_valid,
    input battery_low,

    output reg failsafe_active,
    output reg motor_enable,
    output reg payload_release_enable
);

    always @(*) begin

        failsafe_active = 1'b0;
        motor_enable = 1'b0;
        payload_release_enable = 1'b0;

        if (reset) begin
            failsafe_active = 1'b1;
        end

        else if (emergency_command ||
                 critical_obstacle ||
                 !sensor_valid ||
                 battery_low) begin

            failsafe_active = 1'b1;
        end

        else if (system_enable) begin

            failsafe_active = 1'b0;
            motor_enable = 1'b1;
            payload_release_enable = 1'b1;

        end

    end

endmodule
