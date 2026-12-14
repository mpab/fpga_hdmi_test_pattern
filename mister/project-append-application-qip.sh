#!/usr/bin/env bash

FP=$(realpath $0) ; PTH=$(dirname "${FP}") ; _ENV_SH="${PTH}/_env.sh" ; . "${_ENV_SH}"

cd "${MB_MISTER_OUT_PATH}" || exit

FILES_QIP="files.qip"
if [ ! -f "${FILES_QIP}" ]; then
    perr "missing: ${FILES_QIP}\n"
    exit
fi

APPLICATIONS_QIP="application_files.qip"
if [ -f "${APPLICATIONS_QIP}" ]; then
    pwrn "file ${APPLICATIONS_QIP} exists, skipping\n"
    exit
fi

append_hdl_folder () {
  # exclude project reference and adapter sources:
  # - reference-* are template/reference HDL, not build sources.
  # - mycore.v is copied to out/mister/rtl by project-replace-core.sh and
  #   is already referenced by files.qip; appending it duplicates the module.
  find "$1" -type f \( -iname "*.sv" -o -iname "*.v" \) \
    -not -iname "reference-*" -not -iname "mycore.v" \
    -exec echo "set_global_assignment -name SYSTEMVERILOG_FILE {}" \; >> "${APPLICATIONS_QIP}"
  pinf "added $1*.sv to ${APPLICATIONS_QIP}\n"
}

echo "" >> "${APPLICATIONS_QIP}"
# TODO: use env settings?
append_hdl_folder "../../app/hdl/"
append_hdl_folder "../../lib/hdl/"
append_hdl_folder "../../mister/hdl/"

if [ ! -f "${FILES_QIP}-bak" ]; then
    cp "${FILES_QIP}" "${FILES_QIP}-bak"
    cat "${APPLICATIONS_QIP}" >> "${FILES_QIP}"
    pinf "added ${APPLICATIONS_QIP} to ${FILES_QIP}\n"
else
    pwrn "${FILES_QIP}-bak exists, skipping\n"
fi