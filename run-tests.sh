#!/bin/bash

set -u -o pipefail

DIR=~/087
WORKDIR=~/087/tests/files
PRJ=bci
UILIB=/usr/share/java
CLASSPATH=${DIR}/${PRJ}-core/${PRJ}-core.jar:${DIR}/${PRJ}-app/${PRJ}-app.jar:${UILIB}/po-uilib.jar
TESTS=tests

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  RED=$'\033[31m'
  GREEN=$'\033[32m'
  BOLD=$'\033[1m'
  RESET=$'\033[0m'
else
  RED=""; GREEN=""; BOLD=""; RESET=""
fi

passes=0
fails=0
total=0

cd ${DIR}
if ! make all; then
  echo "${RED}${BOLD}BUILD FAILED${RESET}: 'make all' returned a non-zero exit status."
  exit 1
fi

cd ${WORKDIR}
shopt -s nullglob
for x in "${DIR}/${TESTS}/"/*.in; do
  ((total++))

  base="${x%.in}"
  outhyp="${base}.outhyp"
  difffile="${base}.diff"
  expected="${DIR}/${TESTS}/expected/$(basename "${base}").out"

  rm -f "${outhyp}" "${difffile}"

  # ---- Run app, mirror ALL output to console, and count bytes ----
  if [[ -e "${base}.import" ]]; then
    bytes=$(java -cp "${CLASSPATH}" -Dimport="${base}.import" -Din="$x" -Dout="${outhyp}" "${PRJ}.app.App" \
            2>&1 | tee >(cat >&2) | wc -c)
    rc=$?
  else
    bytes=$(java -cp "${CLASSPATH}" -Din="$x" -Dout="${outhyp}" "${PRJ}.app.App" \
            2>&1 | tee >(cat >&2) | wc -c)
    rc=$?
  fi

  if (( rc != 0 )) || (( bytes > 0 )); then
    ((fails++))
    echo "${RED}${BOLD}FAIL${RESET}${RED}: $x. (exit status ${rc}; ${bytes} bytes printed)${RESET}"
    if [[ -f "${outhyp}" && -f "${expected}" ]]; then
      diff -cB -w "${expected}" "${outhyp}" > "${difffile}" || true
    fi
    continue
  fi

  if [[ ! -f "${expected}" ]]; then
    ((fails++))
    echo "${RED}${BOLD}FAIL${RESET}${RED}: $x. Expected file not found: ${expected}${RESET}"
    continue
  fi

  diff -cB -w "${expected}" "${outhyp}" > "${difffile}"
  if [[ -s "${difffile}" ]]; then
    ((fails++))
    echo "${RED}${BOLD}FAIL${RESET}${RED}: $x. See file ${difffile}${RESET}"
  else
    ((passes++))
    echo "${GREEN}${BOLD}SUCCESS${RESET}: $x."
  fi
done
shopt -u nullglob

cd ${DIR}
make clean

if (( total == 0 )); then
  echo "No tests found in ${DIR}/${TESTS}"
else
  echo
  echo "Summary: ${GREEN}${BOLD}${passes} passed${RESET}, ${RED}${BOLD}${fails} failed${RESET} (total ${total})."
fi
