#!/usr/bin/env bash
# Read-only audit of vital environment packages.
# It does not install packages and does not modify the environment.
# Exit status is non-zero when a vital package is missing or is not a
# valid package on the current distro.

set -u

perr() { printf 'ERROR: %s\n' "$*" >&2; }
pwrn() { printf 'WARNING: %s\n' "$*" >&2; }
pok()  { printf 'OK: %s\n' "$*"; }

# All packages installed by ./reference_tooling/fpga-docker/docker/Dockerfile.
# The list mirrors that Dockerfile's `apt-get install` set exactly so the
# host and container environments can be compared package-by-package.
# `tcl` is included; it supplies `/usr/bin/tclsh`. `scripts/audit-toolchain.sh`
# separately checks the `tclsh` and `xsct` tools, so this overlap is intentional.
# `libssl3` is not in the Dockerfile and is not checked; the bundled Xilinx
# CMake uses its own `libssl.so.10` from the mounted Apps tree.
VITAL_PACKAGES=(
    curl
    locales
    tzdata
    git
    tcl
    build-essential
    nano
    libglib2.0-0
    libncurses5
    libtinfo5
    libncurses5-dev
    libncursesw5-dev
    libxext6
    libxrender1
    libxtst6
    libxi6
    x11-utils
    jq
    less
    libconfig-dev
    libpci-dev
    libsmbios-c2
    pax-utils
    python3
    python-is-python3
    python3-click
    python3-jinja2
    python3-libsmbios
    python3-pip
    python3-scapy
    python3-yaml
    lsb-release
    rsync
    tcpdump
    tshark
    zip
    zstd
    libswt-gtk-4-java
    dbus-x11
    at-spi2-core
    xvfb
    gnome-icon-theme
)

found=0
missing=0
invalid=0

echo "=== Vital package audit ==="

for pkg in "${VITAL_PACKAGES[@]}"; do
    if dpkg -s "$pkg" >/dev/null 2>&1; then
        pok "$pkg installed"
        found=$((found + 1))
        continue
    fi

    candidate=$(apt-cache policy "$pkg" | sed -n 's/^  Candidate: //p')
    if [ -n "$candidate" ] && [ "$candidate" != "(none)" ]; then
        pwrn "$pkg not installed (available: $candidate)"
        missing=$((missing + 1))
    else
        perr "$pkg is not an installable package on this distro"
        invalid=$((invalid + 1))
    fi
done

echo
printf 'Summary: found=%d missing=%d invalid=%d\n' "$found" "$missing" "$invalid"

if [ "$missing" -ne 0 ] || [ "$invalid" -ne 0 ]; then
    printf 'FAILED\n'
    exit 1
fi

printf 'PASSED\n'
exit 0
