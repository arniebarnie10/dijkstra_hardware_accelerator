#ifndef ACCELERATOR_H
#define ACCELERATOR_H
#include <stdint.h>

typedef struct DijkstraAccel DijkstraAccel;

// Return pointer to MMIO accelerator registers
DijkstraAccel *dijkstra_get(void);

// High-level Dijkstra hardware function
void dijkstra_hw(uint32_t *dist, const uint32_t *graph, uint32_t n, uint32_t src);

// Low-level helpers
void dijkstra_accel_load_graph(DijkstraAccel *acc, const uint32_t *graph, uint32_t n);

void dijkstra_accel_run(DijkstraAccel *acc, uint32_t n, uint32_t src);

void dijkstra_accel_read_dist(DijkstraAccel *acc, uint32_t *dist, uint32_t n);
#endif