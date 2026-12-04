#!/usr/bin/env bash
# Enumerate project tooling requirements and report FOUND / NOT FOUND.
# Classes:
#   REQUIRED    - needed for the core HDL/Verilator/test workflow
#   PLATFORM    - needed for a specific target platform (Mister, Xilinx, PYNQ)
#   ALTERNATIVE - an alternate path, not required if the primary path is available
#   OPTIONAL    - helper/documentation dependency
# Exit status is non-zero only when a REQUIRED tool is missing.

set -u

found=0
missing=0
required_missing=0
platform_missing=0
optional_missing=0

check_tool() {
    name=$1
    cls=$2
    if command -v "$name" >/dev/null 2>&1; then
        printf '%-24s %-12s FOUND   %s\n' "$name" "$cls" "$(command -v "$name")"
        found=$((found + 1))
    else
        printf '%-24s %-12s NOT FOUND\n' "$name" "$cls"
        missing=$((missing + 1))
        case "$cls" in
            REQUIRED) required_missing=$((required_missing + 1)) ;;
            PLATFORM) platform_missing=$((platform_missing + 1)) ;;
            OPTIONAL|ALTERNATIVE) optional_missing=$((optional_missing + 1)) ;;
        esac
    fi
}

check_sdl3() {
    if [ -n "${SDL3_DIR:-}" ] && [ -d "$SDL3_DIR" ]; then
        printf '%-24s %-12s FOUND   %s\n' "SDL3 SDK" "REQUIRED" "$SDL3_DIR"
        found=$((found + 1))
    else
        printf '%-24s %-12s NOT FOUND\n' "SDL3 SDK" "REQUIRED"
        missing=$((missing + 1))
        required_missing=$((required_missing + 1))
    fi
}

echo "=== Core project tooling ==="
check_tool bash       REQUIRED
check_tool sh         REQUIRED
check_tool git        REQUIRED
check_tool make       REQUIRED
check_tool realpath   REQUIRED
check_tool dirname    REQUIRED
check_tool basename   REQUIRED
check_tool uname      REQUIRED
check_tool sed        REQUIRED
check_tool grep       REQUIRED
check_tool awk        REQUIRED
check_tool cp         REQUIRED
check_tool rm         REQUIRED
check_tool mkdir      REQUIRED
check_tool cat        REQUIRED
check_tool head       REQUIRED
check_tool python3    REQUIRED
check_tool tclsh      REQUIRED

echo
echo "=== HDL / Verilator / formatting ==="
check_tool verilator   REQUIRED
check_tool g++         REQUIRED
check_tool verible-verilog-format REQUIRED
check_tool verible-verilog-lint   REQUIRED
check_sdl3
check_tool sdl2-config ALTERNATIVE

echo
echo "=== Mister platform ==="
check_tool quartus_sh PLATFORM
check_tool ssh        PLATFORM

echo
echo "=== Xilinx / Vivado / Vitis platform ==="
check_tool vivado     PLATFORM
check_tool vitis      PLATFORM
check_tool xsct       PLATFORM
check_tool xsct.bat   ALTERNATIVE
check_tool bootgen    PLATFORM
check_tool xilinx     PLATFORM
check_tool cygpath    OPTIONAL
check_tool ps         PLATFORM
check_tool pgrep      PLATFORM
check_tool pkill      PLATFORM
check_tool xargs      PLATFORM

echo
echo "=== Documentation and optional build paths ==="
check_tool leaf       OPTIONAL
check_tool cmake      ALTERNATIVE

echo
printf 'Summary: FOUND=%d NOT FOUND=%d\n' "$found" "$missing"
printf 'Missing: required=%d platform=%d optional/alternative=%d\n' \
    "$required_missing" "$platform_missing" "$optional_missing"

if [ "$required_missing" -ne 0 ]; then
    exit 1
fi
exit 0
