    .text
    .globl _start

_start:
    addi.w  $r2,  $r0, 5
    addi.w  $r3,  $r0, 3
    add.w   $r4,  $r2, $r3
    sub.w   $r5,  $r4, $r3
    slt     $r6,  $r3, $r2
    and     $r7,  $r2, $r3
    andi    $r8,  $r2, 1
    or      $r9,  $r2, $r3
    ori     $r10, $r0, 0x80
    xor     $r11, $r2, $r3
    sll.w   $r12, $r3, $r2
    slli.w  $r13, $r3, 2
    srli.w  $r14, $r12, 3
    mul.w   $r15, $r2, $r3
    cpucfg  $r16, $r0
    lu12i.w $r20, 0x1c001
    pcaddu12i $r21, 0

    st.w    $r4,  $r20, 0
    ld.w    $r22, $r20, 0
    st.b    $r10, $r20, 4
    ld.b    $r23, $r20, 4

    beq     $r6, $r0, failed
    bne     $r6, $r0, branch_ok
failed:
    b       failed
branch_ok:
    b       call_test
    b       failed

call_test:
    bl      subroutine
after_call:
    st.w    $r24, $r20, 8
    b       success
subroutine:
    addi.w  $r24, $r0, 0x55
    jirl    $r0, $r1, 0

success:
    st.w    $r5,  $r20, 12
    st.w    $r6,  $r20, 16
    st.w    $r7,  $r20, 20
    st.w    $r8,  $r20, 24
    st.w    $r9,  $r20, 28
    st.w    $r10, $r20, 32
    st.w    $r11, $r20, 36
    st.w    $r12, $r20, 40
    st.w    $r13, $r20, 44
    st.w    $r14, $r20, 48
    st.w    $r15, $r20, 52
    st.w    $r16, $r20, 56
    st.w    $r21, $r20, 60
    st.w    $r22, $r20, 64
    st.w    $r23, $r20, 68
    st.w    $r24, $r20, 72
    addi.w  $r25, $r0, 0x5a
    st.b    $r25, $r20, 76
    ld.b    $r26, $r20, 76
    st.w    $r26, $r20, 80
    st.w    $r24, $r20, 0xfc
done:
    b       done
