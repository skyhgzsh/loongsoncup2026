#include <regdef.h>

    .text
    .p2align 2
    .global _start

// Bare-metal form of supervisor UTEST_MATRIX.  The body is deliberately
// identical apart from its completion marker and terminal self-loop.
_start:
    li.w        a0, 0x1c400000
    li.w        a1, 0x1c410000
    li.w        a2, 0x1c420000
    li.w        a3, 96
    or          t8, zero, zero

.Lloop1:
    beq         t8, a3, .Lloop1end
    slli.w      t0, t8, 2
    slli.w      t2, t8, 9
    add.w       t0, a0, t0
    add.w       t2, a1, t2
    or          t1, zero, zero

.Lloop2:
    beq         t1, a3, .Lloop2end
    ld.w        t7, t0, 0
    slli.w      a4, t1, 9
    add.w       a4, a2, a4
    or          t4, t2, zero
    or          t3, zero, zero

.Lloop3:
    beq         t3, a3, .Lloop3end
    ld.w        t5, t4, 0
    ld.w        t6, t4, 4
    ld.w        s0, t4, 8
    ld.w        s1, t4, 12
    ld.w        s2, a4, 0
    ld.w        s3, a4, 4
    ld.w        s4, a4, 8
    ld.w        s5, a4, 12
    mul.w       t5, t7, t5
    mul.w       t6, t7, t6
    mul.w       s0, t7, s0
    mul.w       s1, t7, s1
    add.w       s2, s2, t5
    add.w       s3, s3, t6
    add.w       s4, s4, s0
    add.w       s5, s5, s1
    st.w        s2, a4, 0
    st.w        s3, a4, 4
    st.w        s4, a4, 8
    st.w        s5, a4, 12
    addi.w      t3, t3, 4
    addi.w      a4, a4, 16
    addi.w      t4, t4, 16
    b           .Lloop3

.Lloop3end:
    addi.w      t1, t1, 1
    addi.w      t0, t0, 512
    b           .Lloop2

.Lloop2end:
    addi.w      t8, t8, 1
    b           .Lloop1

.Lloop1end:
    li.w        t0, 0x1c7ffffc
    li.w        t1, 0xc0dec0de
    st.w        t1, t0, 0
.Ldone:
    b           .Ldone
