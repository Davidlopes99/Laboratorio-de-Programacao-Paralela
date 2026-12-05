#include <stdio.h>
#include <string.h>

void bubbleSortParallel(int *values, int size, int threads);
void bubbleSortSequential(int *values, int size);

int main(void) {
    const int inputs[][8] = {
        {8, 7, 6, 5, 4, 3, 2, 1},
        {2, 1, 2, 1, 2, 1, 2, 1},
        {9, -2, 5, 5, 0, 7, -9, 4},
        {-3, -2, -1, 0, 1, 2, 3, 4},
    };

    for (size_t item = 0; item < sizeof inputs / sizeof inputs[0]; ++item) {
        for (int size = 0; size <= 8; ++size) {
            for (int threads = 1; threads <= 4; threads *= 2) {
                int expected[8], parallel[8];
                memcpy(expected, inputs[item], sizeof expected);
                memcpy(parallel, inputs[item], sizeof parallel);
                bubbleSortSequential(expected, size);
                bubbleSortParallel(parallel, size, threads);
                if (memcmp(expected, parallel, sizeof expected) != 0) {
                    fprintf(stderr, "Mismatch: input %zu, size %d, threads %d\n", item, size, threads);
                    return 1;
                }
            }
        }
    }

    puts("Parallel sorting matches the sequential reference.");
    return 0;
}
