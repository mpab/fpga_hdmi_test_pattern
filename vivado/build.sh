#!/usr/bin/env bash
FP=$(realpath $0) ; PTH=$(dirname "${FP}") ; _ENV_SH="${PTH}/_env.sh" ; . "${_ENV_SH}"

if [ ! -f "${MB_VIVADO_XPR_FP}" ]; then
    perr "missing ${MB_VIVADO_XPR_FP}\n"
    exit 1
fi
vivado -mode batch -notrace -source "${MB_VIVADO_PROJ_PATH}/build.tcl" | grep -E 'ERROR:|WARNING:|INFO:|OK:'
_VIVADO_RC=${PIPESTATUS[0]}
exit "${_VIVADO_RC}"
