# STM32H753 Rust Development Environment

Setup scripts and tools for embedded Rust development on STM32H753 microcontrollers, specifically targeting the NUCLEO-H753ZI development board.

## Overview

This repository provides automated setup scripts for creating a complete Rust embedded development environment on Ubuntu 22.04 LTS, including the Embassy async runtime framework for STM32 microcontrollers.

## Prerequisites

- Ubuntu 22.04 LTS (or compatible Linux distribution)
- NUCLEO-H753ZI development board (or compatible STM32H753 board)
- USB cable for ST-Link connection
- Internet connection for downloading tools

## Quick Start

1. **Setup Development Environment**
   ```bash
   ./setup-stm32-rust.sh
   ```
   This installs Rust, embedded toolchain, and debugging tools.

2. **Create Embassy Project**
   ```bash
   ./create-embassy-project.sh
   ```
   Creates a new async Rust project with Embassy framework.

3. **Flash and Run**
   ```bash
   cd embassy-h753
   cargo embed
   ```

## Scripts

### setup-stm32-rust.sh

Installs and configures the complete embedded Rust toolchain:

- **Rust toolchain** via rustup (stable channel)
- **ARM Cortex-M7 target** (thumbv7em-none-eabihf) for STM32H753
- **probe-rs tools** for debugging and flashing
  - `probe-rs` - Debug probe driver
  - `cargo-embed` - Flash and debug with RTT support
  - `cargo-flash` - Simple flashing tool
- **cargo-generate** for project templating
- **cargo-binutils** for binary inspection
- **ST-Link udev rules** for USB permissions
- **System dependencies** (libusb, picocom, etc.)

### create-embassy-project.sh

Creates a new Embassy-based STM32H753 project with:

- **Embassy async runtime** configured for STM32H753ZI
- **Example application** with:
  - LED blinking on PB0 (green LED on NUCLEO board)
  - UART communication at 2MHz on USART3 (PD8/PD9)
  - RTT debugging output via defmt
- **Build configuration** for Cortex-M7
- **cargo-embed configuration** for easy flashing and debugging

## Project Structure

After running `create-embassy-project.sh`:

```
embassy-h753/
├── .cargo/
│   └── config.toml      # Cargo build configuration
├── src/
│   └── main.rs          # Main application (blinky + UART)
├── Cargo.toml           # Project dependencies
└── Embed.toml           # cargo-embed configuration
```

## Hardware Configuration

### NUCLEO-H753ZI Pinout

- **LED**: PB0 (User LED, green)
- **UART3**: 
  - TX: PD8
  - RX: PD9
  - Baud: 2,000,000 (2MHz)
- **Debug**: ST-Link V3 integrated debugger

### Connections

1. Connect NUCLEO board via USB (ST-Link port)
2. Optional: Connect UART monitor to see serial output

## Usage

### Building the Project

```bash
cd embassy-h753
cargo build
```

### Flashing and Debugging

```bash
# Flash and run with RTT console
cargo embed

# Alternative: just flash
cargo flash --chip STM32H753ZITx
```

### Monitoring Serial Output

```bash
# Connect to UART at 2MHz
picocom -b 2000000 /dev/ttyACM0
```

### Checking Connected Devices

```bash
# List connected probes
probe-rs list

# Check USB devices
lsusb | grep STM
```

## Troubleshooting

### Permission Issues

If you get USB permission errors:
```bash
# Reload udev rules
sudo udevadm control --reload-rules
sudo udevadm trigger

# Add user to dialout group
sudo usermod -a -G dialout $USER
# Logout and login again
```

### Build Errors

```bash
# Clean build
cargo clean
cargo build

# Update dependencies
cargo update
```

### Connection Issues

```bash
# Test probe connection
probe-rs info

# Reset board while connecting
cargo embed --connect-under-reset
```

## Dependencies

### Embassy Framework

- `embassy-executor` - Async task executor
- `embassy-time` - Async timers and delays
- `embassy-stm32` - STM32 HAL with async support

### Core Dependencies

- `cortex-m` - Cortex-M processor support
- `cortex-m-rt` - Runtime for Cortex-M
- `defmt` - Efficient logging framework
- `defmt-rtt` - RTT transport for defmt
- `panic-probe` - Panic handler for embedded

## Environment Variables

- `PROJECT` - Project name (default: "embassy-h753")
- `DEFMT_LOG` - Log level for defmt (default: "info")

## Resources

- [Embassy Documentation](https://embassy.dev/)
- [STM32H753 Reference Manual](https://www.st.com/resource/en/reference_manual/rm0433-stm32h742-stm32h743753-and-stm32h750-value-line-advanced-armbased-32bit-mcus-stmicroelectronics.pdf)
- [NUCLEO-H753ZI Board](https://www.st.com/en/evaluation-tools/nucleo-h753zi.html)
- [probe-rs Documentation](https://probe.rs/)
- [Rust Embedded Book](https://docs.rust-embedded.org/book/)

## License

MIT License

Copyright (c) 2024

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.