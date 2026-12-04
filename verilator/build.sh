#!/usr/bin/env bash
FP=$(realpath $0) ; PTH=$(dirname "${FP}") ; _ENV_SH="${PTH}/_env.sh" ; . "${_ENV_SH}"

if [ "$MB_VERILATOR_BUILD_OPT" = "cmake" ]; then
  cd "${MB_VERILATOR_CFG_PATH}" || exit 1
  cmake -GNinja -S . -B "$MB_VERILATOR_OUT_PATH" || exit 1
  cmake --build "$MB_VERILATOR_OUT_PATH" || exit 1
elif [ "${MB_VERILATOR_BUILD_OPT}" = "make" ]; then
  mkdir -p "${MB_APP_OUT_PDIR}" || exit 1
  cd "${MB_APP_OUT_PDIR}" || exit 1
  make -f "${MB_VERILATOR_CFG_PATH}Makefile" || exit 1
else
  perr "unknown value for MB_VERILATOR_BUILD_OPT: $MB_VERILATOR_BUILD_OPT\n"
  exit 1
fi

pinf "verilator build artifacts -> $MB_VERILATOR_OUT_PATH\n"
