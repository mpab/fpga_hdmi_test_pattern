#!/usr/bin/env bash

FP=$(realpath $0) ; PTH=$(dirname "${FP}") ; _ENV_SH="${PTH}/_env.sh" ; . "${_ENV_SH}"

cp "${MB_WORKSPACE_ROOT}/docs/specific/README.md" "${MB_WORKSPACE_ROOT}/"
cat "${MB_WORKSPACE_ROOT}/docs/generic/README.md" >> "${MB_WORKSPACE_ROOT}/README.md"
