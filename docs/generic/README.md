## Quick Start

```sh

# To build all valid targets
make

# To build for Xilinx/AMD (vivado/vitis)
# (defaults to Pynq-Z2)
make -f xilinx.mk

# To build for mister (quartus)
make -f mister/Makefile

# To build for Verilator
make -f verilator/Makefile

# COMING SOON...
# To build for gowin
# (defaults to Tang Nano 20K)
make -f gowin/Makefile
```

## Folder Layout

```text
├── docs              documentation
├── .env              generated environment variable files
├── .env/env.mk            make environment variables
├── .env/env.py            python environment variables
├── .env/env.sh            shell environment variables
├── .env/env.tcl           tcl environment variables
├── hdl               application firmware for all platforms
├── mister            mister platform (DE10 Nano)
├── out               build artifacts (and generated projects)
├── pynq              pynq sub-project for xilinx/AMD
├── README.md         readme - composed from ./docs
├── TODO.md           backlog
├── verilator         verilator simulation platform
├── vitis             vitis sub-project for xilinx/AMD platform
├── vivado            vivado sub-project for xilinx/AMD platform
├── vivado-Pynq-Z2    Pynq-Z2 xilinx/AMD platform target
└── xilinx.mk         make for orchestrating xilinx/AMD platform
```

## Prerequisites

### General

A Linux/MSYS2/WSL2 environment which supports:

- shell scripting
- GNU make > 4.x
- git
- (optional) python

### xilinx/AMD platform

- Tested on Xilinx/AMD toolchain > 2021.2  < 2026.1 (although other versions may work)
- Vitis toolchain on path
- XILINX_VERSION defined as an environment variable which tracks the current active xilinx/AMD toolchain
- XILINX_BOARD_STORE_PATH defined as an environment variable which tracks the current active xilinx/AMD toolchain
  - Linux/WSL2
    - XILINX_BOARD_STORE_PATH="$HOME/.Xilinx/Vivado/${XILINX_VERSION}/xhub/board_store/xilinx_board_store/"
  - Windows/MSYS
    - XILINX_BOARD_STORE_PATH=$(cygpath -m "$APPDATA/Xilinx/Vivado/${XILINX_VERSION}/xhub/board_store/xilinx_board_store/")

```sh
XILINX_VERSION=$(vivado -version | grep "vivado v" | sed "s/^.*vivado v//" | sed "s/ (64-bit)//")
```

### mister platform (DE10 Nano)

quartus toolchain and quartus_sh on the path (version 17 recommended)

#### mister platform (DE10 Nano) - interact with mister target

Configure mister host in ./.env/host_mister

```sh
# ssh to mister host
./mister/ssh-host.sh

# copy bitstream to mister host ./media/fat/_PROJECT/
./mister/scp-to-host.sh
```

### verilator simulation platform

vitis/vivado should be installed  
make (or cmake)

### Build Artifacts (./out/...) MB_APP_*

Naming convention for platform-dependent project output.

./out/${PLATFORM}_${PROJECT}_${TOOLCHAIN_VERSION}

### Dependency Management

- Build dependencies are dictated by Makefiles
- Build specifics are implemented in scripts

## PYNQ Overlay - copy overlay artifacts

Expects that a file: '${MB_WORKSPACE_ROOT}.env/host_pynq' is present and is an ssh target.

e.g.

```text
xilinx@host.lan
```

```sh
./pynq/scp-to-host.sh
```

## Configuration and Customization

### Environment Variables

Environment variables are available to:

- Makefiles via .env/env.mk
- Python scripts via .env/env.py
- Shell scripts via .env/env.sh
- tcl scripts via .env/env.tcl

All env vars are available to all toolchains (with some exclusions/exceptions).  
To recreate (will not overwrite if env files exist).

```sh
./scripts/env-generate.sh

# to view
make -f ./scripts/env-print.mk
python ./scripts/env-print.py
./scripts/env-print.sh
tclsh ./scripts/env-print.tcl
```
