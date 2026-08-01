    .text
    .p2align 2
    .global _start

_start:
    lu12i.w $r4, 0x1c400
    addi.w   $r5, $r0, 0x5a
    st.b     $r5, $r4, 0
    ld.b     $r6, $r4, 0
    st.b     $r6, $r4, 1

.Ldone:
    b .Ldone
