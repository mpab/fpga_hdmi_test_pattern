#!/usr/bin/env sh

FP=$(realpath $0) ; PTH=$(dirname "${FP}") ; _ENV_SH="${PTH}/_env.sh" ; . "${_ENV_SH}"

cd "${MB_MISTER_OUT_PATH}" || exit

safe_cp() {
	[ ! -f "$1" ] && pwrn "no source\n $1\n" && return
	rm -rf "$2"
	[ -f "$2" ] && perr "failed to remove target\n $2\n" && return
	cp "$1" "$2"
	pinf "copied\n $1\n $2\n"
}

exit_if_no_fp () {
  if [ ! -f "$1" ]; then
	perr "missing file: $1\n"
	exit
fi
}

# TODO: PATH/MYCORE_V used in multiple places - move to env
MYCORE_V="mycore.v"
PROJECT_CORE_SRC="${MB_MISTER_PLATFORM_HDL_PATH}${MYCORE_V}"
exit_if_no_fp "${PROJECT_CORE_SRC}"

PROJECT_CORE_DST="${MB_MISTER_OUT_RTL_PATH}${MYCORE_V}"
exit_if_no_fp "${PROJECT_CORE_DST}"

if [ ! -f "$PROJECT_CORE_DST-bak" ]; then
	safe_cp "${PROJECT_CORE_DST}" "${PROJECT_CORE_DST}-bak"
fi
safe_cp "${PROJECT_CORE_SRC}" "${PROJECT_CORE_DST}"

TEMPLATE_SV_FP="${MB_MISTER_OUT_PROJ_TEMPLATE_PATH}Template.sv"
exit_if_no_fp "${TEMPLATE_SV_FP}"

CHK_TOP_SV_PATCH_FP="${MB_MISTER_PLATFORM_HDL_PATH}top.sv.patch"
exit_if_no_fp "${CHK_TOP_SV_PATCH_FP}"

TOP_SV_PATCH_FP="${MB_MISTER_OUT_PATH}top.sv.patch"
safe_cp "${CHK_TOP_SV_PATCH_FP}" "${TOP_SV_PATCH_FP}"

if [ "$MB_DISTRO_NAME" = "MINGW64_NT" ]; then
  # mitigates 'Reversed (or previously applied) patch detected!  Assume -R? [n] n'
  # patch gets confused by mixed line-endings on msys
  dos2unix "${TOP_SV_PATCH_FP}"
fi

TOP_SV_FP="${MB_MISTER_OUT_PATH}${MB_MISTER_OPT}.sv"
safe_cp "${TEMPLATE_SV_FP}" "${TOP_SV_FP}"
patch "${TOP_SV_FP}" "${TOP_SV_PATCH_FP}"

# cleanup
rm -rf "${TOP_SV_PATCH_FP}"
