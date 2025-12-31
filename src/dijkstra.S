    .section .text
    .globl dijkstra_sw
    .type dijkstra_sw, @function
    dijkstra_sw:
    addi    sp, sp, -80

    // Save callee-saved regs and ra
    sw      ra, 76(sp)
    sw      s0, 72(sp)
    sw      s1, 68(sp)
    sw      s2, 64(sp)
    sw      s3, 60(sp)
    sw      s4, 56(sp)
    sw      s5, 52(sp)
    sw      s6, 48(sp)

    // Argument mapping
    mv      s0, a0          // s0 = dist*
    mv      s1, a1          // s1 = graph*
    mv      s2, a2          // s2 = n
    mv      s3, a3          // s3 = src
    addi    s4, sp, 0       // s4 = &visited[0]
    li      s5, 0x3f3f3f3f  // s5 = INF

    li      t0, 0           // i = 0
init_loop:
    beq     t0, s2, init_done
 
    slli    t1, t0, 2       // offset = i * 4
    add     t2, s0, t1      // &dist[i]
    sw      s5, 0(t2)       // dist[i] = INF
 
    add     t3, s4, t0      // &visited[i]
    sb      x0, 0(t3)       // visited[i] = 0
 
    addi    t0, t0, 1
    j       init_loop

init_done:
    // dist[src] = 0
    slli    t1, s3, 2
    add     t2, s0, t1
    sw      x0, 0(t2)
 
    // iter = 0
    li      s6, 0
 
outer_loop:
    bge     s6, s2, done    // if iter >= n: done
 
    // min = INF, u = -1
    mv      t4, s5          // t4 = min
    li      t5, -1          // t5 = u
    li      t0, 0           // v = 0
find_min_loop:
    beq     t0, s2, find_min_done
 
    // if (visited[v] != 0) skip
    add     t2, s4, t0      // &visited[v]
    lb      t3, 0(t2)
    bne     t3, x0, next_v
 
    // t3 = dist[v]
    slli    t1, t0, 2
    add     t2, s0, t1      // &dist[v]
    lw      t3, 0(t2)
 
    // if (dist[v] < min) { min = dist[v]; u = v; }
    bge     t3, t4, next_v
    mv      t4, t3          // min = dist[v]
    mv      t5, t0          // u = v
next_v:
    addi    t0, t0, 1
    j       find_min_loop
find_min_done:
    // if (u == -1) break;
    li      t1, -1
    beq     t5, t1, done
 
    // visited[u] = 1
    add     t2, s4, t5      // &visited[u]
    li      t3, 1
    sb      t3, 0(t2)
 
    // dist_u = dist[u] in t3
    slli    t1, t5, 2
    add     t2, s0, t1      // &dist[u]
    lw      t3, 0(t2)       // t3 = dist[u]
 
    // ------------------------------------------------------------
    // relax loop: for v in [0, n)
    // ------------------------------------------------------------
    li      t0, 0           // v = 0
relax_loop:
    beq     t0, s2, relax_done
 
    // idx = u * n + v
    // (use M extension mul)
    mul     t6, t5, s2      // u * n
    add     t6, t6, t0      // u*n + v
    slli    t6, t6, 2       // byte offset *4
    add     t2, s1, t6      // &graph[u*n + v]
    lw      t4, 0(t2)       // w
 
    // if (w == INF) skip
    beq     t4, s5, relax_next
 
    // alt = dist_u + w
    add     t6, t3, t4      // t6 = alt
 
    // load dist[v]
    slli    t1, t0, 2
    add     t4, s0, t1      // &dist[v]
    lw      t1, 0(t4)       // t1 = dist[v]
 
    // if (alt < dist[v]) dist[v] = alt;
    bge     t1, t6, update_dist
    j       relax_next

update_dist:
    sw      t6, 0(t4)
 
relax_next:
    addi    t0, t0, 1
    j       relax_loop
 
relax_done:
    addi    s6, s6, 1       // iter++
    j       outer_loop

done:
    // Restore saved registers and return
    lw      s6, 48(sp)
    lw      s5, 52(sp)
    lw      s4, 56(sp)
    lw      s3, 60(sp)
    lw      s2, 64(sp)
    lw      s1, 68(sp)
    lw      s0, 72(sp)
    lw      ra, 76(sp)
    addi    sp, sp, 80
    ret
 
    .size dijkstra_sw, .-dijkstra_sw

