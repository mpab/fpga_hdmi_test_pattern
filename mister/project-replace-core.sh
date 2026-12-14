#!/usr/bin/env bash

FP=$(realpath $0)
PTH=$(dirname "${FP}")
_ENV_SH="${PTH}/_env.sh"
. "${_ENV_SH}"

cd "${MB_MISTER_OUT_PATH}" || exit

safe_cp() {
	[ ! -f "$1" ] && pwrn "no source\n $1\n" && return
	rm -rf "$2"
	[ -f "$2" ] && perr "failed to remove target\n $2\n" && return
	cp "$1" "$2"
	pinf "copied\n $1\n $2\n"
}

exit_if_no_fp() {
	if [ ! -f "$1" ]; then
		perr "missing file: $1\n"
		exit
	fi
}

# TODO - define in env?
MYCORE_V="mycore.v"
MYCORE_SRC_FP="${MB_MISTER_PLATFORM_HDL_PATH}${MYCORE_V}"
MYCORE_DST_FP="${MB_MISTER_OUT_RTL_PATH}${MYCORE_V}"

# files.qip references rtl/mycore.v. The adapter must be copied there; it is
# not appended as a second source by project-append-application-qip.sh.
exit_if_no_fp "${MYCORE_SRC_FP}"
safe_cp "${MYCORE_SRC_FP}" "${MYCORE_DST_FP}"

# Prefer a project-specific HDL patch; fall back to the shared patch template.
if [ -f "${MB_MISTER_PLATFORM_HDL_PATH}top.sv.patch" ]; then
    export MB_MISTER_PLATFORM_PATCH_PATH="${MB_MISTER_PLATFORM_HDL_PATH}"
else
    export MB_MISTER_PLATFORM_PATCH_PATH="${MB_MISTER_PROJ_DIR}/patch/"
fi

TEMPLATE_SV_FP="${MB_MISTER_OUT_PROJ_TEMPLATE_PATH}Template.sv"
exit_if_no_fp "${TEMPLATE_SV_FP}"

CHK_TOP_SV_PATCH_FP="${MB_MISTER_PLATFORM_PATCH_PATH}top.sv.patch"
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
