#!/bin/bash
# verify.sh - Master acceptance script for ghostty-m2
# Team Alpha - Infrastructure & Build System
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo "========================================"
echo "    Ghostty M2 Verification Suite"
echo "========================================"
echo "Project root: $PROJECT_ROOT"
echo "Date: $(date)"
echo ""

# Track verification status
TOTAL_STEPS=5
PASSED_STEPS=0

# Step 1: Toolchain verification
echo "[1/$TOTAL_STEPS] Verifying toolchain..."
if "$SCRIPT_DIR/verify_toolchain.sh"; then
    echo "✅ Step 1 passed: Toolchain verification"
    ((PASSED_STEPS++))
else
    echo "❌ Step 1 failed: Toolchain verification"
    exit 1
fi
echo ""

# Step 2: Build check
echo "[2/$TOTAL_STEPS] Building ghostty-m2..."
cd "$PROJECT_ROOT"
if zig build -Doptimize=ReleaseFast 2>&1; then
    echo "✅ Step 2 passed: Build successful"
    ((PASSED_STEPS++))
else
    echo "❌ Step 2 failed: Build failed"
    echo "   Note: If GTK-related errors occur, this is expected until"
    echo "   Team Beta completes the GTK removal work."
    exit 1
fi
echo ""

# Step 3: Run tests
echo "[3/$TOTAL_STEPS] Running tests..."
if zig build test 2>&1; then
    echo "✅ Step 3 passed: Tests successful"
    ((PASSED_STEPS++))
else
    echo "❌ Step 3 failed: Tests failed"
    exit 1
fi
echo ""

# Step 4: Application binary check
echo "[4/$TOTAL_STEPS] Checking application binary..."
APP_PATH="$PROJECT_ROOT/zig-out/bin/ghostty"
if [[ -f "$APP_PATH" ]]; then
    echo "✅ Application binary found at: $APP_PATH"
    ((PASSED_STEPS++))
else
    echo "❌ Step 4 failed: Application binary not found"
    echo "   Expected at: $APP_PATH"
    exit 1
fi
echo ""

# Step 5: Architecture verification
echo "[5/$TOTAL_STEPS] Verifying binary architecture..."
BINARY_INFO=$(file "$APP_PATH")
if echo "$BINARY_INFO" | grep -q "arm64"; then
    echo "✅ Binary is arm64 (Apple Silicon)"
    echo "   $BINARY_INFO"
    ((PASSED_STEPS++))
else
    echo "❌ Step 5 failed: Binary is not arm64"
    echo "   $BINARY_INFO"
    exit 1
fi
echo ""

# Summary
echo "========================================"
echo "    Verification Complete"
echo "========================================"
echo ""
echo "Results: $PASSED_STEPS/$TOTAL_STEPS steps passed"
echo ""

if [[ $PASSED_STEPS -eq $TOTAL_STEPS ]]; then
    echo "🎉 All verifications passed!"
    echo ""
    echo "ghostty-m2 is ready for:"
    echo "  - Development work"
    echo "  - Integration testing"
    echo "  - CI/CD pipeline"
    exit 0
else
    echo "⚠️  Some verifications failed"
    exit 1
fi

