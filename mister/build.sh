#!/usr/bin/env sh

FP=$(realpath $0) ; PTH=$(dirname "${FP}") ; _ENV_SH="${PTH}/_env.sh" ; . "${_ENV_SH}"

[ ! -f "${MB_MISTER_PROJ_QPF_FP}" ] && perr "missing project: ${MB_MISTER_PROJ_QPF_FP}\n" && exit

# TODO: PATH/MYCORE_V used in multiple places - move to env
MYCORE_V="mycore.v"
PROJECT_CORE_SRC="${MB_MISTER_PLATFORM_HDL_PATH}${MYCORE_V}"
PROJECT_CORE_DST="${MB_MISTER_OUT_RTL_PATH}${MYCORE_V}"
diff "${PROJECT_CORE_SRC}" "${PROJECT_CORE_DST}" >/dev/null
[ "$?" != 0 ] && perr "${PROJECT_CORE_SRC} != ${PROJECT_CORE_DST}\n" && exit 1

QUARTUS_SH=$(command -v quartus_sh)
[ -z "${QUARTUS_SH}" ] && perr "quartus_sh required to build\n" && exit

cd "${MB_MISTER_OUT_PATH}" || exit
if ! quartus_sh --flow compile "${MB_MISTER_OPT}.qpf"; then
  perr "quartus compile failed\n"
  exit 1
fi
