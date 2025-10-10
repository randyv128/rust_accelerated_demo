#!/bin/bash

# Cross-compilation setup for macOS ARM -> Linux ARM64 (Graviton)

echo "🔧 Setting up cross-compilation for Graviton deployment..."

# Add Linux ARM64 target to Rust
rustup target add aarch64-unknown-linux-gnu

# Install cross-compilation toolchain (requires Homebrew)
if ! command -v aarch64-linux-gnu-gcc &> /dev/null; then
    echo "Installing cross-compilation toolchain..."
    brew install FiloSottile/musl-cross/musl-cross
    # Alternative: Use Docker-based cross-compilation
fi

# Configure Cargo for cross-compilation
mkdir -p ~/.cargo
cat >> ~/.cargo/config.toml << EOF
[target.aarch64-unknown-linux-gnu]
linker = "aarch64-linux-gnu-gcc"

[env]
CC_aarch64_unknown_linux_gnu = "aarch64-linux-gnu-gcc"
CXX_aarch64_unknown_linux_gnu = "aarch64-linux-gnu-g++"
AR_aarch64_unknown_linux_gnu = "aarch64-linux-gnu-ar"
EOF

echo "✅ Cross-compilation setup complete!"
echo "💡 To build for Graviton, use:"
echo "   cargo build --target aarch64-unknown-linux-gnu --release"