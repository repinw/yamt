#!/usr/bin/env bash
# Runs a command in one of two test slots, so at most two sessions on this
# PC run Flutter tests at the same time, or three while memory allows. Takes
# whichever slot is free, else waits until one frees up, then runs the command
# once and returns its exit code.
#
#   tool/test_slot.sh rtk test flutter test -j 1 -d flutter-tester <paths>
#
# Slot 1 is the lock file of the former one-run lock
# (`flock -o ~/.cache/yamt-flutter-test.lock …`), so runs that still use that
# command count as slot 1.
#
# Slot 3 is only for `flutter test` runs (the analyzer needs too much memory),
# and only while slots 1 and 2 are busy and at least 10 GB of memory and 8 GB
# of swap are free.
set -uo pipefail

if (($# == 0)); then
  echo "usage: tool/test_slot.sh <command> [args…]" >&2
  exit 64
fi

lock_dir=${YAMT_TEST_LOCK_DIR:-$HOME/.cache}
slots=("$lock_dir/yamt-flutter-test.lock" "$lock_dir/yamt-flutter-test-2.lock")
third_slot="$lock_dir/yamt-flutter-test-3.lock"
min_available_kb=$((10 * 1024 * 1024))
min_swap_free_kb=$((8 * 1024 * 1024))
meminfo=/proc/meminfo
mkdir -p "$lock_dir"

# The lock stays on this shell's descriptor. The command runs without it
# (like `flock -o`), so a daemon it leaves behind cannot keep the slot.
take_slot() {
  local slot
  for slot in "$@"; do
    if ! exec {lock_fd}>>"$slot"; then
      echo "test_slot: cannot open lock file $slot" >&2
      exit 69
    fi
    if flock -n "$lock_fd"; then
      return 0
    fi
    exec {lock_fd}>&-
  done
  return 1
}

is_flutter_test() {
  local previous='' arg
  for arg in "$@"; do
    [[ $previous == flutter && $arg == test ]] && return 0
    previous=$arg
  done
  return 1
}

# Fails when a value is missing or the file cannot be read.
memory_allows_third() {
  local key value _ available='' swap_free=''
  [[ -r $meminfo ]] || return 1
  while read -r key value _; do
    case $key in
      MemAvailable:) available=$value ;;
      SwapFree:) swap_free=$value ;;
    esac
  done <"$meminfo"
  [[ $available =~ ^[0-9]+$ && $swap_free =~ ^[0-9]+$ ]] &&
    ((available >= min_available_kb && swap_free >= min_swap_free_kb))
}

# Reads the memory only while holding the slot, so two waiting runs never
# start on the same reading.
take_third_slot() {
  take_slot "$third_slot" || return 1
  memory_allows_third && return 0
  exec {lock_fd}>&-
  return 1
}

waiting_message="both test slots are busy, waiting…"
third_allowed=
if is_flutter_test "$@"; then
  third_allowed=1
  waiting_message="both test slots are busy and the third is taken or lacks memory, waiting…"
fi

announced=
until take_slot "${slots[@]}" || { [[ -n $third_allowed ]] && take_third_slot; }; do
  if [[ -z $announced ]]; then
    echo "test_slot: $waiting_message" >&2
    announced=1
  fi
  sleep 1
done

# The trap is set before the start, so a signal never leaves the command
# running without its slot. `<&0` keeps stdin, which bash would otherwise
# replace with /dev/null for a background command.
child=
trap '[[ -n $child ]] && kill -TERM "$child" 2>/dev/null' TERM INT HUP
"$@" <&0 {lock_fd}>&- &
child=$!

# `wait` returns early when a trapped signal arrives; wait again for the
# command's own exit code.
wait "$child"
status=$?
while kill -0 "$child" 2>/dev/null; do
  wait "$child"
  status=$?
done
exit "$status"
