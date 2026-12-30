CC ?= gcc
MPICC ?= mpicc
MPIRUN ?= mpirun
CFLAGS ?= -std=c11 -O2 -Wall -Wextra
MPIFLAGS ?= -O2 -Wall -Wextra
BUILD_DIR ?= build
BENCH_DIR ?= benchmark-output

.PHONY: all build test test-omp test-mpi bench clean

all: build

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(BUILD_DIR)/sort.o: Trabalho_OMP/bubble_sort.c | $(BUILD_DIR)
	$(CC) $(CFLAGS) -fopenmp -Dmain=benchmark_main -c $< -o $@

$(BUILD_DIR)/test-sort: Trabalho_OMP/test_sort.c $(BUILD_DIR)/sort.o | $(BUILD_DIR)
	$(CC) $(CFLAGS) -fopenmp Trabalho_OMP/test_sort.c $(BUILD_DIR)/sort.o -o $@

$(BUILD_DIR)/naive: Trabalho_mpi_1/Naive.c | $(BUILD_DIR)
	$(MPICC) $(MPIFLAGS) $< -lm -o $@

$(BUILD_DIR)/bag: Trabalho_mpi_1/Bag_Of_Tasks.c | $(BUILD_DIR)
	$(MPICC) $(MPIFLAGS) $< -lm -o $@

build: $(BUILD_DIR)/test-sort $(BUILD_DIR)/naive $(BUILD_DIR)/bag

test-omp: $(BUILD_DIR)/test-sort
	./$(BUILD_DIR)/test-sort

test-mpi: $(BUILD_DIR)/naive $(BUILD_DIR)/bag
	MPIRUN="$(MPIRUN)" bash scripts/test-mpi.sh "$(BUILD_DIR)"

test: test-omp test-mpi

bench:
	bash Trabalho_OMP/benchmark.sh $(BENCH_DIR)

clean:
	rm -rf $(BUILD_DIR) $(BENCH_DIR)
