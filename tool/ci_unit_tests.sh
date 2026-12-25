#!/usr/bin/env bash
# Runs one part of the selected unit and widget tests, so several runners
# share the suite:
#
#   MODE=all tool/ci_unit_tests.sh 1/3
#   MODE=list TESTS=<file with one path per line> tool/ci_unit_tests.sh 2/3
#
# MODE and TESTS come from .github/actions/select-unit-tests. LIST_ONLY=1
# prints the test files of the part instead of running them.
#
# `flutter test --total-shards` splits the tests inside each file, so every
# part would still compile and load every file, which takes most of the time.
# This script splits the files: part i of n takes every n-th file of the
# sorted list, so the parts together are the whole list and none overlap.
set -euo pipefail

part=${1:-}
if ! [[ $part =~ ^([1-9][0-9]*)/([1-9][0-9]*)$ ]] ||
  ((BASH_REMATCH[1] > BASH_REMATCH[2])); then
  echo "usage: $0 <part>/<parts>" >&2
  exit 64
fi
index=${BASH_REMATCH[1]}
total=${BASH_REMATCH[2]}

case "${MODE:-}" in
  all) selected=(test) ;;
  list)
    mapfile -t selected <"$TESTS"
    # Without a path, find would search the whole repository.
    if [ "${#selected[@]}" -eq 0 ]; then
      echo "$TESTS names no test." >&2
      exit 1
    fi
    ;;
  *)
    echo "MODE must be all or list, not '${MODE:-}'" >&2
    exit 64
    ;;
esac

# find fails on a path that does not exist, and that ends the script.
files=$(find "${selected[@]}" -type f -name '*_test.dart' | LC_ALL=C sort -u)
if [ -z "$files" ]; then
  echo "The selection holds no test file." >&2
  exit 1
fi
own=$(awk -v i="$index" -v n="$total" 'NR % n == i % n' <<<"$files")
paths=()
[ -z "$own" ] || mapfile -t paths <<<"$own"

if [ -n "${LIST_ONLY:-}" ]; then
  [ "${#paths[@]}" -eq 0 ] || printf '%s\n' "${paths[@]}"
  exit 0
fi

echo "Part $part: ${#paths[@]} of $(wc -l <<<"$files") test files"
# Without a path, flutter test would run the whole suite.
if [ "${#paths[@]}" -eq 0 ]; then
  exit 0
fi
flutter test "${paths[@]}"
