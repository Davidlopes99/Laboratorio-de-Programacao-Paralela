#!/usr/bin/env bash
set -eu

BUILD_DIR="${1:-build}"
MPIRUN="${MPIRUN:-mpirun}"

check_match() {
  local pattern="$1"
  shift
  local out
  out="$("$@")"
  if ! printf '%s\n' "$out" | grep -Eq "$pattern"; then
    echo "Expected pattern '$pattern' not found in output:" >&2
    printf '%s\n' "$out" >&2
    return 1
  fi
}

for method in $(seq 1 10); do
  check_match '100: 25$' timeout 15s "$MPIRUN" --oversubscribe -n 3 "./$BUILD_DIR/naive" 100 "$method"
done

for method in $(seq 1 9); do
  check_match '100: 25 +tempo=' timeout 15s "$MPIRUN" --oversubscribe -n 3 "./$BUILD_DIR/bag" 100 "$method"
done

check_match '1: 0$' timeout 15s "$MPIRUN" --oversubscribe -n 1 "./$BUILD_DIR/naive" 1 3
check_match '1: 0 +tempo=' timeout 15s "$MPIRUN" --oversubscribe -n 3 "./$BUILD_DIR/bag" 1 3
check_match '1000000: 78498 +tempo=' timeout 15s "$MPIRUN" --oversubscribe -n 3 "./$BUILD_DIR/bag" 1000000 8
check_match '1000000: 78498$' timeout 15s "$MPIRUN" --oversubscribe -n 3 "./$BUILD_DIR/naive" 1000000 8

for exe in naive bag; do
  set +e
  timeout 15s "$MPIRUN" --oversubscribe -n 2 "./$BUILD_DIR/$exe" abc 1 >/dev/null 2>&1
  code=$?
  set -e
  test "$code" -eq 1
done

echo "All 19 MPI modes and boundary checks passed."
