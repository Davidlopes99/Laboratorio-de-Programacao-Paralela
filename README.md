# Parallel Programming Lab

C exercises and experiments in shared-memory parallelism with OpenMP and message passing with MPI. The OpenMP sorting exercise reports sequential timings and timings with two and four threads. The MPI folder contains a naive implementation and a bag-of-tasks implementation.

| Path | Contents |
| --- | --- |
| [Trabalho_OMP](Trabalho_OMP) | OpenMP sorting exercise. |
| [Trabalho_mpi_1](Trabalho_mpi_1) | MPI exercises using two workload distribution approaches. |
| [Trabalhos_aula](Trabalhos_aula) | In-class exercises. |

## Build from source

Use a Linux environment with GCC and an MPI distribution that provides `mpicc`. From the repository root:

```sh
gcc -fopenmp Trabalho_OMP/bubble_sort.c -o /tmp/parallel-lab-bubble-sort
mpicc Trabalho_mpi_1/Naive.c -lm -o /tmp/parallel-lab-naive
mpicc Trabalho_mpi_1/Bag_Of_Tasks.c -lm -o /tmp/parallel-lab-bag-of-tasks
```

Read each example's source for its inputs and process-count requirements. When comparing timings, record the input size, thread or process count, and machine configuration.


## Correctness before timing

The OpenMP implementation uses alternating even and odd passes. Within a pass, every comparison touches a disjoint pair. A reduction combines each thread's swap flag. [The correctness test](Trabalho_OMP/test_sort.c) compares several array sizes and thread counts against the sequential implementation.

To reproduce the MPI sanity check after building the two programs above:

```sh
mpirun -n 2 /tmp/parallel-lab-naive 100 1
mpirun -n 2 /tmp/parallel-lab-bag-of-tasks 100 1
```

Both strategies should count 25 primes. The small input checks correctness. For performance comparisons, run multiple trials on the same machine with a larger fixed input, record the process or thread count, and report the median with the compiler and runtime versions.
