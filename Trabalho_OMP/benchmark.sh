#!/usr/bin/env bash
set -euo pipefail
output=${1:-benchmark-output}
mkdir -p "$output"
build=$(mktemp -d)
trap 'rm -f "$build/sort.o" "$build/benchmark"; rmdir "$build"' EXIT
gcc -std=c11 -O2 -Wall -Wextra -fopenmp -Dmain=legacy_main -c Trabalho_OMP/bubble_sort.c -o "$build/sort.o"
gcc -std=c11 -O2 -Wall -Wextra -fopenmp Trabalho_OMP/benchmark.c "$build/sort.o" -o "$build/benchmark"
export OMP_DYNAMIC=FALSE OMP_PROC_BIND=FALSE OMP_THREAD_LIMIT=4
{
    uname -smr
    lscpu | sed -nE '/^(Architecture|CPU\(s\)|Model name|Thread\(s\) per core|Core\(s\) per socket|Hypervisor vendor):/p'
    printf 'Available logical CPUs: %s\n' "$(nproc)"
    gcc --version | sed -n '1p'
    printf 'libgomp: %s\n' "$(readlink -f "$(gcc -print-file-name=libgomp.so)")"
    printf 'Flags: -std=c11 -O2 -Wall -Wextra -fopenmp\n'
    printf 'OpenMP: dynamic teams disabled, no affinity, team limit 4\n'
} | tee "$output/environment.txt"
"$build/benchmark" > "$output/openmp.csv"
cat "$output/openmp.csv"
