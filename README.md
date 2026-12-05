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
