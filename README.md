# Flight Controller (Xilinx Vivado / Verilog HDL)

FPGA-based quadcopter flight controller implemented in Verilog HDL for Xilinx Vivado, targeting a **50 MHz** system clock (`flight_controller_timing.xdc`).

## Project Structure

```text
.
├── rtl/
│   ├── flight_controller_top.v      # Top-level integration module
│   ├── sensor_chain.v               # Sensor fusion + capture chain
│   ├── sensor_fusion.v              # Complementary attitude estimator (roll, pitch, yaw)
│   ├── sensor_interface.v           # Sensor validation & capture registers
│   ├── obstacle_detector.v          # LiDAR distance threshold classifier
│   ├── watchdog_timer.v             # Heartbeat watchdog & reset request
│   ├── navigation_fsm.v             # Autonomous mission state machine
│   ├── failsafe_controller.v        # Safety gating for motors & payload release
│   ├── attitude_controller.v        # Roll / pitch / yaw PID wrapper
│   ├── altitude_controller.v        # Altitude PID wrapper
│   ├── pid_controller.v             # Generic signed PID controller
│   ├── quad_mixerv.v                # Quadcopter X-frame motor mixer with saturation
│   ├── motor_pwm.v                  # 4-channel ESC PWM generator (1–2 ms @ 50 Hz)
│   ├── servo_controller.v           # Payload release servo PWM generator (0–180°)
│   ├── register_bank.v              # Control, config, telemetry & fault registers
│   ├── uart_register_interface.v    # Framed UART register read/write bridge (sync 0xA5)
│   ├── uart_rx.v                    # 8N1 UART receiver with 2-FF synchronizer
│   ├── uart_tx.v                    # 8N1 UART transmitter
│   ├── spi_master.v                 # Configurable SPI master
│   └── i2c_master.v                 # Open-drain I2C master
├── constraints/
│   └── flight_controller_timing.xdc # 50 MHz (20 ns) system clock constraint
├── sim/
│   ├── tb_flight_controller_top.v   # Top-level integration testbench
│   ├── tb_altitude_controller.v
│   ├── tb_attitude_controller.v
│   ├── tb_failsafe_controller.v
│   ├── tb_i2c_master.v
│   ├── tb_motor_pwm.v
│   ├── tb_navigation_fsm.v
│   ├── tb_obstacle_detector.v
│   ├── tb_pid_controller.v
│   ├── tb_quad_mixer.v
│   ├── tb_register_bank.v
│   ├── tb_sensor_chain.v
│   ├── tb_sensor_fusion.v
│   ├── tb_sensor_interface.v
│   ├── tb_sensor_simulator.v
│   ├── tb_servo_controller.v
│   ├── tb_spi_master.v
│   ├── tb_uart_loopback.v
│   ├── tb_uart_register_interface.v
│   ├── tb_uart_tx.v
│   └── tb_watchdog_timer.v
├── .gitignore
└── README.md
```

## Module Hierarchy

- **`flight_controller_top`** (`CLK_FREQ = 50_000_000`, `BAUD_RATE = 115200`, `WATCHDOG_TIMEOUT = 50_000_000`)
  - `sensor_chain` → `sensor_fusion`, `sensor_interface`
  - `obstacle_detector`
  - `watchdog_timer`
  - `navigation_fsm`
  - `failsafe_controller`
  - `attitude_controller` → `pid_controller` (×3: roll, pitch, yaw)
  - `altitude_controller` → `pid_controller` (×1)
  - `quad_mixerv`
  - `motor_pwm`
  - `servo_controller`
  - `register_bank`
  - `uart_register_interface` → `uart_rx`, `uart_tx`
  - `spi_master`
  - `i2c_master`

## Using in Xilinx Vivado

1. Create a new RTL project in Vivado.
2. Add all Verilog files from `rtl/` as **Design Sources**.
3. Set `flight_controller_top` as the **Top Module**.
4. Add `constraints/flight_controller_timing.xdc` as a **Constraints** file.
5. Note: add your board-specific pin assignments (`PACKAGE_PIN` / `IOSTANDARD`) in a separate `.xdc` file before bitstream generation.

## Notes

- Default `uart_register_interface` protocol uses sync byte `0xA5`, command `0x01` (write) or `0x02` (read), 8-bit register address, and 16-bit big-endian data.
- Initial PID gains in `flight_controller_top.v` (`KP=2, KI=0, KD=1`) are starting simulation values and should be tuned for hardware flight.
- The empty template stub `quad_mixer.v` was omitted because `flight_controller_top.v` instantiates `quad_mixerv`.
