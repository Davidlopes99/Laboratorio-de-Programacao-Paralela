#!/usr/bin/env bash
set -euo pipefail

BUILD_DIR="${1:-build}"
MPIRUN="${MPIRUN:-mpirun}"

for method in $(seq 1 10); do
  timeout 15s "$MPIRUN" --oversubscribe -n 3 "./$BUILD_DIR/naive" 100 "$method" | grep -E '100: 25$'
done

for method in $(seq 1 9); do
  timeout 15s "$MPIRUN" --oversubscribe -n 3 "./$BUILD_DIR/bag" 100 "$method" | grep -E '100: 25 +tempo='
done

timeout 15s "$MPIRUN" --oversubscribe -n 1 "./$BUILD_DIR/naive" 1 3 | grep -E '1: 0$'
timeout 15s "$MPIRUN" --oversubscribe -n 3 "./$BUILD_DIR/bag" 1 3 | grep -E '1: 0 +tempo='
timeout 15s "$MPIRUN" --oversubscribe -n 3 "./$BUILD_DIR/bag" 1000000 8 | grep -E '1000000: 78498 +tempo='
timeout 15s "$MPIRUN" --oversubscribe -n 3 "./$BUILD_DIR/naive" 1000000 8 | grep -E '1000000: 78498$'

for exe in naive bag; do
  set +e
  timeout 15s "$MPIRUN" --oversubscribe -n 2 "./$BUILD_DIR/$exe" abc 1
  code=$?
  set -e
  test "$code" -eq 1
done

echo "All 19 MPI modes and boundary checks passed."
