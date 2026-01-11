#!/bin/bash
# stress_output.sh - High-speed output stress test for ghostty-m2
# Team Alpha - Infrastructure & Build System
# 
# Usage: ./stress_output.sh [test_number]
#   test_number: 1-4 (optional, runs all if not specified)

set -euo pipefail

echo "========================================"
echo "    Ghostty M2 Output Stress Test"
echo "========================================"
echo ""

run_test_1() {
    echo "[Test 1] Continuous output (10,000 lines)..."
    echo "---"
    local start_time=$(date +%s.%N)
    for i in {1..10000}; do
        echo "Line $i: $(date +%H:%M:%S.%N)"
    done
    local end_time=$(date +%s.%N)
    local duration=$(echo "$end_time - $start_time" | bc)
    echo "---"
    echo "✅ Test 1 complete: 10,000 lines in ${duration}s"
    echo ""
}

run_test_2() {
    echo "[Test 2] Large chunk output (50,000 lines)..."
    echo "---"
    local start_time=$(date +%s.%N)
    yes "STRESS TEST LINE - ghostty-m2 terminal output stress test" | head -n 50000
    local end_time=$(date +%s.%N)
    local duration=$(echo "$end_time - $start_time" | bc)
    echo "---"
    echo "✅ Test 2 complete: 50,000 lines in ${duration}s"
    echo ""
}

run_test_3() {
    echo "[Test 3] 256-color output test..."
    echo "---"
    # Foreground colors
    echo "Foreground colors (256):"
    for i in {0..255}; do
        printf "\e[38;5;${i}m█"
        if (( (i + 1) % 32 == 0 )); then
            printf "\e[0m\n"
        fi
    done
    printf "\e[0m\n"
    
    # Background colors
    echo "Background colors (256):"
    for i in {0..255}; do
        printf "\e[48;5;${i}m "
        if (( (i + 1) % 32 == 0 )); then
            printf "\e[0m\n"
        fi
    done
    printf "\e[0m\n"
    echo "---"
    echo "✅ Test 3 complete: 256-color rendering"
    echo ""
}

run_test_4() {
    echo "[Test 4] ANSI escape sequence test..."
    echo "---"
    echo -e "\e[1mBold text\e[0m"
    echo -e "\e[2mDim text\e[0m"
    echo -e "\e[3mItalic text\e[0m"
    echo -e "\e[4mUnderlined text\e[0m"
    echo -e "\e[5mBlinking text\e[0m"
    echo -e "\e[7mReversed text\e[0m"
    echo -e "\e[9mStrikethrough text\e[0m"
    echo ""
    echo "Combined styles:"
    echo -e "\e[1;3;4mBold + Italic + Underline\e[0m"
    echo -e "\e[31;1mBold Red\e[0m \e[32;1mBold Green\e[0m \e[34;1mBold Blue\e[0m"
    echo ""
    echo "Cursor movement:"
    echo -e "Start\e[10CMove 10 right"
    echo -e "Line 1\nLine 2\e[1AUp one line, then continue"
    echo ""
    echo "---"
    echo "✅ Test 4 complete: ANSI escape sequences"
    echo ""
}

# Main execution
if [[ $# -eq 0 ]]; then
    echo "Running all tests..."
    echo ""
    run_test_1
    run_test_2
    run_test_3
    run_test_4
else
    case $1 in
        1) run_test_1 ;;
        2) run_test_2 ;;
        3) run_test_3 ;;
        4) run_test_4 ;;
        *)
            echo "Unknown test: $1"
            echo "Usage: $0 [1-4]"
            exit 1
            ;;
    esac
fi

echo "========================================"
echo "    Stress Test Complete"
echo "========================================"

