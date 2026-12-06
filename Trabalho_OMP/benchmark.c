#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <omp.h>

void bubbleSortParallel(int *values, int size, int threads);
void bubbleSortSequential(int *values, int size);

enum { trials = 7 };

int main(void) {
    const int sizes[] = {2000, 10000};
    const int variants[] = {0, 1, 2, 4};
    omp_set_dynamic(0);
    if (omp_get_thread_limit() < 4) {
        fputs("Need a four-thread OpenMP team for this comparison.\n", stderr);
        return 1;
    }
    puts("size,threads,trial,seconds");

    for (size_t s = 0; s < sizeof sizes / sizeof sizes[0]; ++s) {
        int size = sizes[s];
        size_t bytes = (size_t)size * sizeof(int);
        int *input = malloc(bytes), *expected = malloc(bytes), *working = malloc(bytes);
        if (!input || !expected || !working) return 1;

        uint32_t state = 42;
        for (int i = 0; i < size; ++i) {
            state = state * UINT32_C(1664525) + UINT32_C(1013904223);
            input[i] = (int)(state % UINT32_C(1000000));
        }
        memcpy(expected, input, bytes);
        bubbleSortSequential(expected, size);
        for (int trial = 0; trial <= trials; ++trial) {
            for (int offset = 0; offset < 4; ++offset) {
                int threads = variants[(trial + offset) % 4];
                memcpy(working, input, bytes);
                double start = omp_get_wtime();
                if (threads) bubbleSortParallel(working, size, threads);
                else bubbleSortSequential(working, size);
                double seconds = omp_get_wtime() - start;
                if (memcmp(working, expected, bytes) != 0) return 1;
                if (trial > 0) printf("%d,%d,%d,%.9f\n", size, threads, trial, seconds);
            }
        }
        free(working);
        free(expected);
        free(input);
    }
    return 0;
}
