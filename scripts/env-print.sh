#!/usr/bin/env bash
ENV_PATH="$(dirname $(dirname $(realpath ${BASH_SOURCE[0]})))/.env/"

. "${ENV_PATH}env.sh"

# print in declaration order
while IFS= read -r LINE || [[ -n "$LINE" ]]; do
  EV="${LINE%%=*}"
  MB_="${EV:0:3}"
  if [[ "${MB_}" == "MB_" ]]; then
    echo ${EV} ${!EV}
  fi
done < "${ENV_PATH}env.sh"
