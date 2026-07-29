    .text
    .p2align 2
    .global _start

// Bare-metal form of supervisor's UTEST_STREAM.  It is linked at the CPU
// reset vector so the standalone CPU testbench does not need to emulate the
// monitor shell command that normally transfers control to UTEST_STREAM.
_start:
    lu12i.w $a0, 0x1c100
    lu12i.w $a1, 0x1c400
    lu12i.w $a2, 0x00300
    add.w    $a2, $a0, $a2

.Lcopy:
    ld.w     $t0, $a0, 0
    st.w     $t0, $a1, 0
    addi.w   $a0, $a0, 4
    addi.w   $a1, $a1, 4
    bne      $a0, $a2, .Lcopy

.Lfinish:
    li.w     $t0, 0x1c7ffffc
    li.w     $t1, 0xc0dec0de
    st.w     $t1, $t0, 0
.Ldone:
    b        .Ldone
