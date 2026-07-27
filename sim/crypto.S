#include <regdef.h>

    .text
    .p2align 2
    .global _start

// Bare-metal form of supervisor UTEST_CRYPTONIGHT.
_start:
    li.w        a0, 0x1c400000
    li.w        a1, 0xdeadbeef
    li.w        a2, 0xfaceb00c
    li.w        a3, 0x100000
    or          t4, zero, a0
    or          t3, zero, zero
    li.w        t0, 0x80000

.Lfill:
    st.w        t3, t4, 0
    addi.w      t3, t3, 1
    addi.w      t4, t4, 4
    bne         t3, t0, .Lfill

    or          t1, zero, zero
    li.w        t2, 0x7ffff
.Lcrypt:
    and         t0, a1, t2
    slli.w      t0, t0, 2
    add.w       t0, a0, t0
    ld.w        t3, t0, 0
    srli.w      t4, a1, 1
    slli.w      t3, t3, 1
    xor         t3, t3, t4
    and         t4, t3, t2
    xor         a2, t3, a2
    slli.w      t4, t4, 2
    st.w        a2, t0, 0
    add.w       t4, a0, t4
    ld.w        t0, t4, 0
    or          a2, zero, t3
    mul.w       t3, t3, t0
    addi.w      t1, t1, 1
    add.w       a1, t3, a1
    st.w        a1, t4, 0
    xor         a1, t0, a1
    bne         a3, t1, .Lcrypt

    li.w        t0, 0x1c7ffffc
    li.w        t1, 0xc0dec0de
    st.w        t1, t0, 0
.Ldone:
    b           .Ldone
