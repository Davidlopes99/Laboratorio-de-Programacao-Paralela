# Parallel Programming Lab

C coursework on shared-memory parallelism with OpenMP, message passing with MPI and vectorization. The main exercises compare sorting implementations and two strategies for distributing prime counting across processes.

| Path | Exercise |
| --- | --- |
| [Trabalho_OMP](Trabalho_OMP) | Sequential bubble sort and parallel odd-even transposition sort |
| [Trabalho_mpi_1](Trabalho_mpi_1) | Static cyclic allocation and dynamic bag-of-tasks prime counting |
| [Trabalhos_aula](Trabalhos_aula) | Supporting OpenMP, MPI and SIMD experiments |

## Compile and verify

Use Linux with GCC and Open MPI. Build from source.

```sh
gcc -std=c11 -O2 -Wall -Wextra -fopenmp -Dmain=legacy_main -c Trabalho_OMP/bubble_sort.c -o /tmp/lab-sort.o
gcc -std=c11 -O2 -Wall -Wextra -fopenmp Trabalho_OMP/test_sort.c /tmp/lab-sort.o -o /tmp/lab-check-sort
/tmp/lab-check-sort
mpicc -O2 -Wall -Wextra Trabalho_mpi_1/Naive.c -lm -o /tmp/lab-naive
mpicc -O2 -Wall -Wextra Trabalho_mpi_1/Bag_Of_Tasks.c -lm -o /tmp/lab-bag
mpirun -n 3 /tmp/lab-naive 100 1
mpirun -n 3 /tmp/lab-bag 100 1
```

Both MPI programs should count 25 primes. The [workflow](.github/workflows/parallel.yml) checks all 10 static and 9 dynamic communication modes on that input, the boundary below 2, rejection of malformed input and both implementations at one million, where the expected count is 78,498.

Within an OpenMP phase, comparison pairs are disjoint. An implicit barrier completes each phase before the next one starts. A bitwise OR reduction tracks whether a round made any swaps. MPI ready sends require matching receives to be posted first. The static distribution preposts receives on rank 0, and bag-of-tasks workers post a receive before announcing availability. In the dynamic strategy, rank 0 distributes work and gathers results.

## Reproducible OpenMP benchmark

```sh
bash Trabalho_OMP/benchmark.sh /tmp/openmp-lab-results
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

At 2,000 elements, synchronization and repeated parallel regions can outweigh the work shared across threads. The small difference at 10,000 elements comes from one VM run. The sequential bubble and odd-even implementations differ in work and memory access patterns, so the gap between their timings cannot be attributed to thread count. MPI totals are correctness checks. No cross-machine MPI performance claims are made.

## Contribution history

David Lopes added the [original sorting exercise](https://github.com/Davidlopes99/Laboratorio-de-Programacao-Paralela/commit/3289343), [MPI and OpenMP class exercises](https://github.com/Davidlopes99/Laboratorio-de-Programacao-Paralela/commit/e58bdaa), and [SIMD dot-product examples](https://github.com/Davidlopes99/Laboratorio-de-Programacao-Paralela/commit/b54a864). The expanded communication checks, ready-send corrections and benchmark harness are an AI-assisted portfolio update.
