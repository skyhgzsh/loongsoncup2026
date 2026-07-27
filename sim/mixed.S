#include <regdef.h>

    .text
    .p2align 2
    .global _start

// Bare-metal form of supervisor UTEST_MIXED.
_start:
    li.w        a0, 0x1c500000
    li.w        a1, 0x1c510000
    li.w        a2, 0x4000
    or          t0, zero, zero
    li.w        t1, 0x9e37

.Lfill:
    xor         t2, t0, t1
    slli.w      t3, t0, 3
    xor         t2, t2, t3
    st.w        t2, a0, 0
    addi.w      a0, a0, 4
    addi.w      t0, t0, 1
    bne         t0, a2, .Lfill

    li.w        a0, 0x1c500000
    li.w        a1, 0x1c510000
    or          t0, zero, zero
    or          s0, zero, zero
    or          s1, zero, zero
    or          s2, zero, zero
    or          s3, zero, zero

.Lstream:
    ld.w        t4, a0, 0
    ld.w        t5, a0, 4
    ld.w        t6, a0, 8
    ld.w        t7, a0, 12
    add.w       s0, s0, t4
    xor         s1, s1, t5
    add.w       s2, s2, t6
    xor         s3, s3, t7
    st.w        s0, a1, 0
    st.w        s1, a1, 4
    st.w        s2, a1, 8
    st.w        s3, a1, 12
    addi.w      a0, a0, 16
    addi.w      a1, a1, 16
    addi.w      t0, t0, 4
    bne         t0, a2, .Lstream

    li.w        a0, 0x1c500000
    li.w        t0, 0x2000
    li.w        t8, 0x3fff
    xor         t1, s0, s1

.Lstride:
    and         t2, t1, t8
    slli.w      t2, t2, 2
    add.w       t3, a0, t2
    ld.w        t4, t3, 0
    xor         t1, t1, t4
    slli.w      t5, t1, 5
    xor         t1, t1, t5
    srli.w      t5, t1, 7
    xor         t1, t1, t5
    andi        t5, t1, 1
    beq         t5, zero, .Leven
    add.w       s0, s0, t4
    b           .Ljoin
.Leven:
    xor         s1, s1, t4
.Ljoin:
    st.w        t1, t3, 0
    addi.w      t0, t0, -1
    bne         t0, zero, .Lstride

    li.w        a0, 0x1c520000
    st.w        s0, a0, 0
    st.w        s1, a0, 4
    st.w        s2, a0, 8
    st.w        s3, a0, 12
    st.w        t1, a0, 16
    li.w        t0, 0x1c7ffffc
    li.w        t1, 0xc0dec0de
    st.w        t1, t0, 0
.Ldone:
    b           .Ldone
