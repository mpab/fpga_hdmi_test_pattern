#!/usr/bin/env bash

FP=$(realpath $0) ; PTH=$(dirname "${FP}") ; _ENV_SH="${PTH}/_env.sh" ; . "${_ENV_SH}"

[ ! -f "${MB_MISTER_PROJ_QPF_FP}" ] && perr "missing project: ${MB_MISTER_PROJ_QPF_FP}\n" && exit

QUARTUS_SH=$(command -v quartus_sh)
[ -z "${QUARTUS_SH}" ] && perr "quartus_sh required to build\n" && exit

cd "${MB_MISTER_OUT_PATH}" || exit
if ! quartus_sh --flow compile "${MB_MISTER_OPT}.qpf"; then
  perr "quartus compile failed\n"
  exit 1
fi
