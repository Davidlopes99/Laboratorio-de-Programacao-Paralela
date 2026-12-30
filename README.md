# Parallel Programming Lab

C coursework on shared-memory parallelism with OpenMP, message passing with MPI, and SIMD vectorization. The main exercises compare sorting implementations and two strategies for distributing prime counting across processes.

[Portfolio case study](https://davidlopes99.github.io/projetos/programacao-paralela/) · [GitHub Actions CI](https://github.com/Davidlopes99/Laboratorio-de-Programacao-Paralela/actions)

| Path | Exercise |
| --- | --- |
| [Trabalho_OMP](Trabalho_OMP) | Sequential bubble sort, parallel odd-even transposition sort, unit tests, and benchmark harness |
| [Trabalho_mpi_1](Trabalho_mpi_1) | Static cyclic allocation (`Naive.c`) and dynamic bag-of-tasks (`Bag_Of_Tasks.c`) prime counting |
| [Trabalhos_aula](Trabalhos_aula) | Supporting OpenMP, MPI, and SIMD C experiments |
| [Makefile](Makefile) | Standardized build, verification (`test-omp`, `test-mpi`), benchmark, and clean targets |

## Compile and verify

Use Linux (or WSL2 on Windows) with GCC, GNU Make, and Open MPI (`sudo apt-get install -y build-essential openmpi-bin libopenmpi-dev`).

```sh
make build
make test
make clean
```

Available targets:

- `make build` — compiles OpenMP sorting checks (`build/test-sort`) and both MPI programs (`build/naive`, `build/bag`) from source.
- `make test` — runs OpenMP sorting correctness tests (`make test-omp`) and all **19 MPI communication modes** (`make test-mpi`: 10 static + 9 dynamic, boundary `n=1`, `n=1,000,000` → `78,498` primes, and invalid argument rejection).
- `make bench` — runs the reproducible OpenMP timing harness and writes raw CSV and environment metadata to `benchmark-output/`.
- `make clean` — removes `build/` and `benchmark-output/`.

Manual commands (equivalent to `make test`):

```sh
gcc -std=c11 -O2 -Wall -Wextra -fopenmp -Dmain=benchmark_main -c Trabalho_OMP/bubble_sort.c -o /tmp/lab-sort.o
gcc -std=c11 -O2 -Wall -Wextra -fopenmp Trabalho_OMP/test_sort.c /tmp/lab-sort.o -o /tmp/lab-check-sort
/tmp/lab-check-sort
mpicc -O2 -Wall -Wextra Trabalho_mpi_1/Naive.c -lm -o /tmp/lab-naive
mpicc -O2 -Wall -Wextra Trabalho_mpi_1/Bag_Of_Tasks.c -lm -o /tmp/lab-bag
mpirun --oversubscribe -n 3 /tmp/lab-naive 100 1
mpirun --oversubscribe -n 3 /tmp/lab-bag 100 1
```

Both MPI programs should count 25 primes up to 100. The [CI workflow](.github/workflows/parallel.yml) runs `make test` on Linux (`ubuntu-latest`) covering all 10 static and 9 dynamic communication modes, the boundary below 2, rejection of malformed input, and both implementations at one million (`78,498` primes).

Within an OpenMP phase, comparison pairs are disjoint. An implicit barrier completes each phase before the next one starts. A bitwise OR reduction tracks whether a round made any swaps. MPI ready sends require matching receives to be posted first. The static distribution preposts receives on rank 0, and bag-of-tasks workers post a receive before announcing availability. In the dynamic strategy, rank 0 distributes work and gathers results.

## Reproducible OpenMP benchmark

```sh
make bench
```

Seven measured trials per configuration follow one warm-up. Each variant receives the same pseudorandom input generated from seed 42. The trial order rotates and the timer covers only sorting, excluding copies and correctness checks. The reference run used a GitHub-hosted Linux VM with four logical CPUs, Intel Xeon 6975P-C reported by the guest, GCC 15.2.0, `-O2`, libgomp, dynamic teams disabled and no thread affinity. [Raw CSV](benchmarks/openmp.csv) · [Environment](benchmarks/environment.txt) · [Source run](https://github.com/Davidlopes99/Laboratorio-de-Programacao-Paralela/actions/runs/47718630091)

| Elements | Sequential bubble (ms) | Odd-even 1 thread (ms) | Odd-even 2 threads (ms) | Odd-even 4 threads (ms) |
| ---: | ---: | ---: | ---: | ---: |
| 2,000 | 6.022 | 1.133 | 2.276 | 2.533 |
| 10,000 | 149.541 | 16.676 | 16.094 | 17.295 |

For thread scaling, use the same odd-even algorithm at one thread as the baseline. Speedup is `T1 / Tp` and efficiency is `speedup / p`.

| Elements | 2-thread speedup · efficiency | 4-thread speedup · efficiency |
| ---: | ---: | ---: |
| 2,000 | 0.50× · 24.9% | 0.45× · 11.2% |
| 10,000 | 1.04× · 51.8% | 0.96× · 24.1% |

At 2,000 elements, synchronization and repeated parallel regions outweigh the work shared across threads (yielding 0.50× at 2 threads and 0.45× at 4 threads). At 10,000 elements, 2 threads reached 1.04× while 4 threads still regressed to 0.96× in this VM run. The sequential bubble and odd-even implementations differ in work and memory access patterns, so the gap between their timings cannot be attributed to thread count. MPI totals are correctness checks. No cross-machine MPI performance claims are made.

## Contribution history

David Lopes added the [original sorting exercise](https://github.com/Davidlopes99/Laboratorio-de-Programacao-Paralela/commit/3289343), [MPI and OpenMP class exercises](https://github.com/Davidlopes99/Laboratorio-de-Programacao-Paralela/commit/e58bdaa), and [SIMD dot-product examples](https://github.com/Davidlopes99/Laboratorio-de-Programacao-Paralela/commit/b54a864). The expanded communication checks, ready-send corrections, benchmark harness, and Makefile hygiene were added in later AI-assisted portfolio updates.
