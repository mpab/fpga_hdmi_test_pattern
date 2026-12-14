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
  find "$1" -type f \( -iname "*.sv" -o -iname "*.v" \) \
    -exec echo "set_global_assignment -name SYSTEMVERILOG_FILE {}" \; >> "${APPLICATIONS_QIP}"
  pinf "added $1*.sv/$1*.v to ${APPLICATIONS_QIP}\n"
}

echo "set_global_assignment -name SDC_FILE ${MB_MISTER_OPT}.sdc" >> "${APPLICATIONS_QIP}"
echo "set_global_assignment -name SYSTEMVERILOG_FILE ${MB_MISTER_OPT}.sv" >> "${APPLICATIONS_QIP}"

echo "" >> "${APPLICATIONS_QIP}"
# use (brittle) relative paths here as quartus chokes on full paths
append_hdl_folder "../../app/hdl/"
append_hdl_folder "../../lib/hdl/"
append_hdl_folder "../../mister/hdl/"

if [ ! -f "${FILES_QIP}-bak" ]; then
    cp "${FILES_QIP}" "${FILES_QIP}-bak"
    mv "${APPLICATIONS_QIP}" "${FILES_QIP}"
    pinf "renamed ${APPLICATIONS_QIP} to ${FILES_QIP}\n"
else
    pwrn "${FILES_QIP}-bak exists, skipping\n"
fi