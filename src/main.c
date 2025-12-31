#include "accelerator.h"
#include <stdint.h>

extern void interrupt_enable(void);
extern int  print(const char *fmt, ...);

extern void dijkstra_sw(uint32_t *dist, const uint32_t *graph, uint32_t n, uint32_t src);

/* Read machine cycle counter (RV32) */
static inline uint32_t get_mcycle(void) {
    uint32_t mcycle;
    __asm__ volatile ("rdcycle %0" : "=r"(mcycle));
    return mcycle;
}

#define N_NODES 4
static const uint32_t INF = 0x3f3f3f3f;

static const uint32_t graph[N_NODES * N_NODES] = {
    //    0,   1,   2,   3
    /*0*/ 0,   1,   4,   INF,
    /*1*/ INF, 0,   2,   6,
    /*2*/ INF, INF, 0,   3,
    /*3*/ INF, INF, INF, 0,
};

int main(void) {
    interrupt_enable();

    uint32_t dist_sw[N_NODES];
    uint32_t dist_hw[N_NODES];

    const uint32_t src = 0;
    uint32_t start, end, cycles_sw, cycles_hw;
    int fails = 0;

    print("=== Dijkstra SW vs HW test ===\n");

    start = get_mcycle();
    dijkstra_sw(dist_sw, graph, N_NODES, src);
    end = get_mcycle();
    cycles_sw = end - start;

    start = get_mcycle();
    dijkstra_hw(dist_hw, graph, N_NODES, src);
    end = get_mcycle();
    cycles_hw = end - start;

    for (uint32_t i = 0; i < N_NODES; i++) {
        if (dist_sw[i] != dist_hw[i]) {
            print("Mismatch at node %u: sw=%u hw=%u\n",
                  i, dist_sw[i], dist_hw[i]);
            fails++;
        }
    }

    if (fails == 0) {
        print("All nodes match between SW and HW.\n");
    } else {
        print("Total mismatches: %d\n", fails);
    }

 // new code implenetation for cycles
    print("Dijkstra SW cycles: %u\n", cycles_sw);
    print("Dijkstra HW cycles: %u\n", cycles_hw);
    if (cycles_hw > 0) {
        print("Speedup (t_sw / t_hw): %u\n", cycles_sw / cycles_hw);
    }

    return fails;
}
