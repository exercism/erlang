#!/usr/bin/env bash

# set -ex

red=$(tput -Txterm setaf 1)
green=$(tput -Txterm setaf 2)
yellow=$(tput -Txterm setaf 3)
reset=$(tput -Txterm sgr0)

failures=()
stub=""

function register_fail () {
  failures+=($1)
}

function restore_stub () {
  if [[ -n "${stub}" && -f "${stub}.bak" ]]; then
    mv -f "${stub}.bak" "${stub}"
  fi
}

# Put the stub back if the script is interrupted during a test
trap restore_stub EXIT

function run_test () {
  local exercise=${1}

  pushd exercises/practice/${exercise} > /dev/null

  stub="$(pwd)/src/${exercise//-/_}.erl"
  mv "${stub}" "${stub}.bak"
  cp .meta/example.erl "${stub}"

  printf "%sTesting%s: %s -- " "${yellow}" "${reset}" "${exercise}"
  output=$(rebar3 eunit)
  if ! [ "$?" == "0" ]; then
    register_fail ${exercise}
    printf "%sFAIL%s\n%s" "${red}" "${reset}" "${output}"
  else
    printf "%sPASS%s\n" "${green}" "${reset}"
  fi

  restore_stub
  rm -rf _deps _build

  popd > /dev/null
}

function main () {
  local config=${1:-config.json}
  local exercises=( $(cat config.json | jq '.exercises.practice[].slug' --raw-output | sort) )

  for e in "${exercises[@]}"; do
    run_test ${e} ${config}
  done
}

main $@

if [[ ${#failures[@]} != 0 ]]; then
  printf "\n\n%d examples have failed:\n\n" ${#failures[@]}

  for e in ${failures[@]}; do printf "* %s\n" ${e}; done

  exit ${#failures[@]}
fi

printf "\n\nCongratulations, all example implementations have passed!\n\n"
printf "                              .sssssssss.\n"
printf "                        .sssssssssssssssssss\n"
printf "                      sssssssssssssssssssssssss\n"
printf "                     ssssssssssssssssssssssssssss\n"
printf "                      @@sssssssssssssssssssssss@ss\n"
printf "                      |s@@@@sssssssssssssss@@@@s|s\n"
printf "               _______|sssss@@@@@sssss@@@@@sssss|s\n"
printf "             /         sssssssss@sssss@sssssssss|s\n"
printf "            /  .------+.ssssssss@sssss@ssssssss.|\n"
printf "           /  /       |...sssssss@sss@sssssss...|\n"
printf "          |  |        |.......sss@sss@ssss......|\n"
printf "          |  |        |..........s@ss@sss.......|\n"
printf "          |  |        |...........@ss@..........|\n"
printf "           \  \       |............ss@..........|\n"
printf "            \  '------+...........ss@...........|\n"
printf "             \________ .........................|\n"
printf "                      |.........................|\n"
printf "                     /...........................\\ \n"
printf "                    |.............................|\n"
printf "                       |.......................|\n"
printf "                           |...............|\n"
printf "\nTake yourself a drink and code on!\n"
