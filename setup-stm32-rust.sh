#!/bin/bash
# STM32H753 Embedded Development Setup for Ubuntu 22.04 LTS
# Installs Rust, embedded tools, and STM32-specific development utilities

set -euo pipefail

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}STM32H753 Embedded Development Setup${NC}"
echo "====================================="

# Update system and install dependencies
echo -e "${YELLOW}Installing system dependencies...${NC}"
sudo apt update
sudo apt install -yq \
    build-essential \
    curl \
    pkg-config \
    libudev-dev \
    libusb-1.0-0-dev \
    libssl-dev \
    unzip \
    git \
    picocom \
    usbutils

# Function to check if Rust is installed
check_rust_installed() {
    if command -v rustc >/dev/null 2>&1 && command -v cargo >/dev/null 2>&1; then
        return 0  # Rust is installed
    else
        return 1  # Rust is not installed
    fi
}

# Uninstall Rust if installed
uninstall_rust() {
    echo -e "${YELLOW}Removing existing Rust installation...${NC}"

    # Remove snap version if exists
    if command -v snap >/dev/null 2>&1 && snap list 2>/dev/null | grep -q rustup; then
        sudo snap remove rustup
    fi

    # Remove rustup version if exists
    if command -v rustup >/dev/null 2>&1; then
        rustup self uninstall -y 2>/dev/null || true
    fi

    # Clean up directories
    rm -rf ~/.cargo ~/.rustup
}

# Install Rust using rustup
install_rust() {
    echo -e "${YELLOW}Installing Rust via rustup...${NC}"
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --default-toolchain stable

    # Source cargo env
    if [ -f "$HOME/.cargo/env" ]; then
        source "$HOME/.cargo/env"
    fi

    # Add the ARM Cortex-M7 target for STM32H753
    echo -e "${YELLOW}Adding ARM Cortex-M7 target...${NC}"
    rustup target add thumbv7em-none-eabihf

    # Install useful Rust components
    rustup component add rust-src rustfmt clippy
}

# Install probe-rs tools (includes cargo-flash, cargo-embed, probe-rs)
install_probe_rs() {
    echo -e "${YELLOW}Installing probe-rs tools via cargo (for Ubuntu 22.04 compatibility)...${NC}"

    # Install probe-rs from source via cargo (works with older glibc)
    cargo install probe-rs-tools --locked

    # This installs:
    # - probe-rs
    # - cargo-embed
    # - cargo-flash

    echo -e "${GREEN}probe-rs tools installed successfully${NC}"
}

# Install cargo-generate (project scaffolding)
install_cargo_generate() {
    echo -e "${YELLOW}Installing cargo-generate...${NC}"
    cargo install cargo-generate --locked
}

# Install additional embedded tools
install_embedded_tools() {
    echo -e "${YELLOW}Installing additional embedded tools...${NC}"

    # cargo-binutils for binary inspection
    cargo install cargo-binutils --locked
    rustup component add llvm-tools
}

# Setup udev rules for ST-Link
setup_udev_rules() {
    echo -e "${YELLOW}Setting up udev rules for ST-Link...${NC}"

    # Create udev rules for ST-Link V2 and V3
    sudo tee /etc/udev/rules.d/49-stlinkv2.rules > /dev/null <<EOF
# STLink V2/V2-1/V3 Programmer
SUBSYSTEM=="usb", ATTR{idVendor}=="0483", ATTR{idProduct}=="3748", MODE="0666"
SUBSYSTEM=="usb", ATTR{idVendor}=="0483", ATTR{idProduct}=="374b", MODE="0666"
SUBSYSTEM=="usb", ATTR{idVendor}=="0483", ATTR{idProduct}=="374e", MODE="0666"
SUBSYSTEM=="usb", ATTR{idVendor}=="0483", ATTR{idProduct}=="374f", MODE="0666"
SUBSYSTEM=="usb", ATTR{idVendor}=="0483", ATTR{idProduct}=="3752", MODE="0666"
SUBSYSTEM=="usb", ATTR{idVendor}=="0483", ATTR{idProduct}=="3753", MODE="0666"
EOF

    # Reload udev rules
    sudo udevadm control --reload-rules
    sudo udevadm trigger
}

# Verify installation
verify_installation() {
    echo -e "\n${GREEN}Verifying installation...${NC}"
    echo "========================="

    # Check Rust
    if command -v rustc >/dev/null 2>&1; then
        echo -e "✓ Rust: $(rustc --version)"
    else
        echo -e "${RED}✗ Rust not found${NC}"
    fi

    # Check Cargo
    if command -v cargo >/dev/null 2>&1; then
        echo -e "✓ Cargo: $(cargo --version)"
    else
        echo -e "${RED}✗ Cargo not found${NC}"
    fi

    # Check target
    if rustup target list --installed | grep -q thumbv7em-none-eabihf; then
        echo -e "✓ ARM target: thumbv7em-none-eabihf installed"
    else
        echo -e "${RED}✗ ARM target not installed${NC}"
    fi

    # Check probe-rs tools
    if command -v probe-rs >/dev/null 2>&1; then
        echo -e "✓ probe-rs: $(probe-rs --version)"
    else
        echo -e "${RED}✗ probe-rs not found${NC}"
    fi

    if command -v cargo-embed >/dev/null 2>&1; then
        echo -e "✓ cargo-embed: installed"
    else
        echo -e "${RED}✗ cargo-embed not found${NC}"
    fi

    if command -v cargo-flash >/dev/null 2>&1; then
        echo -e "✓ cargo-flash: installed"
    else
        echo -e "${RED}✗ cargo-flash not found${NC}"
    fi

    # Check cargo-generate
    if command -v cargo-generate >/dev/null 2>&1; then
        echo -e "✓ cargo-generate: installed"
    else
        echo -e "${RED}✗ cargo-generate not found${NC}"
    fi
}

# Main installation logic
main() {
    if check_rust_installed; then
        echo -e "${YELLOW}Rust is already installed, reinstalling...${NC}"
        uninstall_rust
    else
        echo -e "${GREEN}Rust is not installed, proceeding with installation...${NC}"
    fi

    # Install everything
    install_rust
    install_probe_rs  # This installs probe-rs, cargo-embed, and cargo-flash
    install_cargo_generate
    install_embedded_tools
    setup_udev_rules

    # Source cargo env for current session
    if [ -f "$HOME/.cargo/env" ]; then
        source "$HOME/.cargo/env"
        export PATH="$HOME/.local/bin:$PATH"
    fi

    # Verify everything is installed
    verify_installation

    echo -e "\n${GREEN}Installation complete!${NC}"
    echo "====================="
    echo ""
    echo "Next steps:"
    echo "1. Restart your terminal or run: source ~/.bashrc"
    echo "2. Connect your NUCLEO-H753ZI board via USB"
    echo "3. Test connection: probe-rs list"
    echo "4. Create a project using the Embassy setup script"
    echo ""
    echo "To test your ST-Link connection:"
    echo "  lsusb | grep STM"
    echo ""
    echo "For UART monitoring:"
    echo "  picocom -b 2000000 /dev/ttyACM0"
}

# Run main installation
main