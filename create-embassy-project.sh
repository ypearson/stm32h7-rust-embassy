#!/usr/bin/env bash
set -euo pipefail

# Simple Embassy STM32H753 Setup for NUCLEO-H753ZI
PROJECT="${PROJECT:-embassy-h753}"

echo "🚀 Simple Embassy STM32H753 Setup (NUCLEO-H753ZI)"
echo "================================================"

# Create project
if [ ! -d "$PROJECT" ]; then
  echo "✓ Creating project: $PROJECT"
  cargo new "$PROJECT" --bin
else
  echo "✓ Project exists: $PROJECT"
fi
cd "$PROJECT"

# Cargo config for cargo-embed
echo "✓ Creating .cargo/config.toml"
mkdir -p .cargo
cat > .cargo/config.toml <<'EOF'
[target.thumbv7em-none-eabihf]
runner = "cargo embed"

[build]
target = "thumbv7em-none-eabihf"
rustflags = [
  "-C", "target-cpu=cortex-m7",
  "-C", "link-arg=--nmagic",
  "-C", "link-arg=-Tlink.x",
  "-C", "link-arg=-Tdefmt.x",
]

[env]
DEFMT_LOG = "info"
EOF

# Add dependencies
echo "✓ Adding dependencies"
cargo add embassy-executor --features "arch-cortex-m,executor-thread"
cargo add embassy-time
cargo add embassy-stm32 --features "stm32h753zi,memory-x,rt,time-driver-tim15,defmt"
cargo add cortex-m --features "critical-section-single-core"
cargo add cortex-m-rt
cargo add defmt
cargo add defmt-rtt
cargo add panic-probe --features "print-defmt"

# Main application
echo "✓ Creating src/main.rs"
cat > src/main.rs <<'RUST_EOF'
#![no_std]
#![no_main]

use defmt::info;
use embassy_executor::Spawner;
use embassy_stm32::gpio::{Level, Output, Speed};
use embassy_stm32::usart::{Config, Uart};
use embassy_stm32::{bind_interrupts, peripherals, usart};
use embassy_time::Timer;
use {defmt_rtt as _, panic_probe as _};

bind_interrupts!(struct Irqs {
    USART3 => usart::InterruptHandler<peripherals::USART3>;
});

#[embassy_executor::main]
async fn main(_spawner: Spawner) {
    info!("Starting Embassy STM32H753!");

    let p = embassy_stm32::init(Default::default());

    // LED on PB0 (green LED on Nucleo)
    let mut led = Output::new(p.PB0, Level::Low, Speed::Low);

    // UART3 at 2MHz
    let mut config = Config::default();
    config.baudrate = 2_000_000;
    let mut uart = Uart::new(
        p.USART3,
        p.PD9,  // RX
        p.PD8,  // TX
        Irqs,
        p.DMA1_CH1,
        p.DMA1_CH2,
        config,
    ).unwrap();

    let _ = uart.write(b"STM32H753 Started!\r\n").await;

    loop {
        led.set_high();
        info!("LED ON");
        let _ = uart.write(b"LED ON\r\n").await;
        Timer::after_millis(500).await;

        led.set_low();
        info!("LED OFF");
        let _ = uart.write(b"LED OFF\r\n").await;
        Timer::after_millis(500).await;
    }
}
RUST_EOF

# Embed.toml for cargo-embed
echo "✓ Creating Embed.toml"
cat > Embed.toml <<'EOF'
[default.general]
chip = "STM32H753ZITx"
connect_under_reset = true

[default.rtt]
enabled = true

[default.reset]
enabled = true
halt_afterwards = false
EOF

# Build
echo "✓ Building project"
cargo build

echo ""
echo "✅ Setup complete!"
echo ""
echo "📁 Project created in: $PROJECT"
echo "   To enter project directory: cd $PROJECT"
echo ""
echo "To flash and run: cargo embed"
echo "Or after clean build: cargo clean && cargo embed"
echo "UART monitor: picocom -b 2000000 /dev/ttyACM0"
echo ""
echo "Note: RTT is enabled - debug output shows in cargo embed console"
echo ""