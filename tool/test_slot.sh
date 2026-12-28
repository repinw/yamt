#!/usr/bin/env bash
# Runs a command in one of four slots, so parallel sessions on this PC do not
# exhaust its memory. Waits until a slot for its kind is free, then runs the
# command once and returns its exit code.
#
#   tool/test_slot.sh rtk test flutter test -j 2 -d flutter-tester <paths>
#
# Slot 1 is the lock file of the former one-run lock
# (`flock -o ~/.cache/yamt-flutter-test.lock …`), so runs that still use that
# command count as slot 1.
#
# `flutter test` runs take slot 1, then 3, then 4, never 2. Everything else
# (analyzer, code generation, rules tests) takes slot 2, then 1, so a short
# check does not wait for long test runs.
#
# Slot 3 opens only while slot 1 is busy, slot 4 only while 1 and 3 are busy.
# Slot 3 needs 8 GB of free memory, or 10 GB while slot 2 is empty: a check may
# start there at any time without a memory check, and the analyzer takes over
# 6 GB. Slot 4 needs 10 GB, and both need 8 GB of free swap. Both also wait
# until the last start in any slot is 90 seconds ago: a run takes its memory
# only after a while, so an earlier reading is too good.
#
# A command that does nothing for five minutes is ended with all its
# processes, and the script exits with 124: a hung test would block the slot
# for every session. Nothing means that no process starts or ends and all of
# them together use less than five seconds of CPU time (a hung test run still
# uses about two). Waiting for a slot does not count.
set -uo pipefail

if (($# == 0)); then
  echo "usage: tool/test_slot.sh <command> [args…]" >&2
  exit 64
fi

lock_dir=${YAMT_TEST_LOCK_DIR:-$HOME/.cache}
first_slot="$lock_dir/yamt-flutter-test.lock"
second_slot="$lock_dir/yamt-flutter-test-2.lock"
third_slot="$lock_dir/yamt-flutter-test-3.lock"
fourth_slot="$lock_dir/yamt-flutter-test-4.lock"
# Its lock lets one run at a time decide about slots 3 and 4, and its
# modification time is the last start in any slot.
start_file="$lock_dir/yamt-flutter-test-start.lock"
start_gap_seconds=90
third_min_available_kb=$((8 * 1024 * 1024))
third_min_available_kb_second_empty=$((10 * 1024 * 1024))
fourth_min_available_kb=$((10 * 1024 * 1024))
min_swap_free_kb=$((8 * 1024 * 1024))
meminfo=/proc/meminfo
check_seconds=10
max_idle_checks=30
min_cpu_ticks=500 # Linux counts 100 ticks per second.
grace_seconds=5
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

# Takes the free memory that the run needs, in kB. Fails when a value is
# missing or the file cannot be read.
memory_allows() {
  local min_available_kb=$1 key value _ available='' swap_free=''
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

last_start_is_old() {
  local last_start
  last_start=$(stat -c %Y "$start_file") &&
    ((EPOCHSECONDS - last_start >= start_gap_seconds))
}

# Runs only under the lock of the start file, so two waiting runs never start
# on the same reading. Slot 4 is tried only when slot 3 is held, not when
# slot 3 is free but lacks memory.
take_checked_slot() {
  local min_available_kb=$third_min_available_kb
  last_start_is_old || return 1
  if ! take_slot "$third_slot"; then
    take_slot "$fourth_slot" || return 1
    min_available_kb=$fourth_min_available_kb
  elif flock -n "$second_slot" true; then
    min_available_kb=$third_min_available_kb_second_empty
  fi
  if memory_allows "$min_available_kb"; then
    touch "$start_file"
    return 0
  fi
  exec {lock_fd}>&-
  return 1
}

take_extra_slot() {
  local start_fd taken=1
  exec {start_fd}>>"$start_file" || return 1
  flock -n "$start_fd" && take_checked_slot && taken=0
  exec {start_fd}>&-
  return "$taken"
}

take_any_slot() {
  if take_slot "${slots[@]}"; then
    touch "$start_file"
    return 0
  fi
  [[ -n $extra_allowed ]] && take_extra_slot
}

# Sets `tree` to the CPU ticks that the given processes and all their
# descendants used, ended children included, followed by the ids of those that
# still run.
read_tree() {
  read -ra tree < <(cat /proc/[0-9]*/stat 2>/dev/null | awk -v roots="$*" '
    BEGIN { split(roots, list, " "); for (i in list) wanted[list[i]] }
    {
      pid = $1
      sub(/.*\) /, "") # The name may contain spaces. Now $1 is the state.
      if ($1 == "Z") next
      pids[++count] = pid
      parent[pid] = $2
      ticks[pid] = $12 + $13 + $14 + $15
    }
    END {
      do {
        grown = 0
        for (pid in parent)
          if (!(pid in wanted) && parent[pid] in wanted) { wanted[pid]; grown = 1 }
      } while (grown)
      for (i = 1; i <= count; i++)
        if (pids[i] in wanted) { sum += ticks[pids[i]]; running = running " " pids[i] }
      print sum + 0 running
    }')
}

# Ends the processes in `tree`. The command itself gets its signal last, so a
# wrapper such as rtk can still print the output of the hung run. The ids come
# from before the first signal, because orphans leave the tree.
end_tree() {
  local step pid second
  for step in descendants all kill; do
    for pid in "${tree[@]:1}"; do
      case $step in
        descendants) [[ $pid == "$child" ]] || kill -TERM "$pid" 2>/dev/null ;;
        all) kill -TERM "$pid" 2>/dev/null ;;
        kill) kill -KILL "$pid" 2>/dev/null ;;
      esac
    done
    for ((second = 0; second < grace_seconds; second++)); do
      read_tree "${tree[@]:1}"
      ((${#tree[@]} > 1)) || return
      sleep 1 {lock_fd}>&-
    done
  done
}

slots=("$second_slot" "$first_slot")
waiting_message="slots 1 and 2 are busy, waiting…"
extra_allowed=
if is_flutter_test "$@"; then
  slots=("$first_slot")
  extra_allowed=1
  waiting_message="slot 1 is busy and slots 3 and 4 are taken, lack memory, or wait for the last start to settle, waiting…"
fi

announced=
until take_any_slot; do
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

# A round ends with the command, a trapped signal, or the timer, and only the
# timer leads to a check. Checks are counted instead of time, so a suspended
# PC does not look like an idle command.
tree=()
seen_pids=
seen_ticks=0
idle_checks=0
while kill -0 "$child" 2>/dev/null; do
  sleep "$check_seconds" {lock_fd}>&- >/dev/null 2>&1 &
  timer=$!
  wait -n "$child" "$timer"
  kill "$timer" 2>/dev/null && continue

  read_tree "$child"
  if [[ ${tree[*]:1} != "$seen_pids" ]] ||
    ((${tree[0]:-0} - seen_ticks >= min_cpu_ticks)); then
    seen_pids=${tree[*]:1}
    seen_ticks=${tree[0]:-0}
    idle_checks=0
  elif ((++idle_checks >= max_idle_checks)); then
    echo "test_slot: idle for $((idle_checks * check_seconds)) s, ending: $*" >&2
    end_tree
    exit 124
  fi
done
wait "$child"
exit "$?"
