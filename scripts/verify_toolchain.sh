#!/bin/bash
# verify_toolchain.sh - Verify ghostty-m2 toolchain requirements
# Team Alpha - Infrastructure & Build System
set -euo pipefail

echo "=== Ghostty M2 Toolchain Verification ==="
echo ""

# Get script directory and project root
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Read expected Zig version from .zig-version if it exists
if [[ -f "$PROJECT_ROOT/.zig-version" ]]; then
    EXPECTED_ZIG=$(cat "$PROJECT_ROOT/.zig-version" | tr -d '[:space:]')
else
    EXPECTED_ZIG="0.15.2"
    echo "⚠️  Warning: .zig-version not found, using default: $EXPECTED_ZIG"
fi

# Check Zig version
echo "[1/4] Checking Zig version..."
if ! command -v zig &> /dev/null; then
    echo "❌ Zig not found in PATH"
    exit 1
fi
ACTUAL_ZIG=$(zig version)
if [[ "$ACTUAL_ZIG" != "$EXPECTED_ZIG" ]]; then
    echo "❌ Zig version mismatch: expected $EXPECTED_ZIG, got $ACTUAL_ZIG"
    exit 1
fi
echo "✅ Zig version: $ACTUAL_ZIG"

# Check architecture
echo "[2/4] Checking architecture..."
ARCH=$(uname -m)
if [[ "$ARCH" != "arm64" ]]; then
    echo "❌ Architecture mismatch: expected arm64, got $ARCH"
    echo "   ghostty-m2 only supports Apple Silicon (arm64)"
    exit 1
fi
echo "✅ Architecture: $ARCH (Apple Silicon)"

# Check macOS version
echo "[3/4] Checking macOS version..."
if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "❌ Not running on macOS"
    exit 1
fi
MACOS_VERSION=$(sw_vers -productVersion)
MAJOR_VERSION=$(echo "$MACOS_VERSION" | cut -d. -f1)
if [[ "$MAJOR_VERSION" -lt 14 ]]; then
    echo "❌ macOS version too old: $MACOS_VERSION (need 14+/Sonoma)"
    exit 1
fi
echo "✅ macOS version: $MACOS_VERSION"

# Check Xcode
echo "[4/4] Checking Xcode..."
if ! command -v xcodebuild &> /dev/null; then
    echo "❌ Xcode not found (xcodebuild not in PATH)"
    echo "   Install Xcode from the App Store"
    exit 1
fi
XCODE_VERSION=$(xcodebuild -version | head -1)
XCODE_BUILD=$(xcodebuild -version | tail -1)
echo "✅ $XCODE_VERSION ($XCODE_BUILD)"

# Check macOS SDK version
SDK_VERSION=$(xcrun --show-sdk-version 2>/dev/null || echo "unknown")
echo "✅ macOS SDK: $SDK_VERSION"

echo ""
echo "=== All toolchain checks passed ==="
echo ""
echo "Summary:"
echo "  Zig:     $ACTUAL_ZIG"
echo "  Arch:    $ARCH"
echo "  macOS:   $MACOS_VERSION"
echo "  Xcode:   $XCODE_VERSION"
echo "  SDK:     $SDK_VERSION"

