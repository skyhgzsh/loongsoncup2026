# user-sample.s
# Build:
#   loongarch32r-linux-gnusf-gcc -nostdlib -Ttext 0x1c300000 user-sample.s -o user-sample.elf
#   loongarch32r-linux-gnusf-objcopy -O binary user-sample.elf user-sample.bin

# define zero	$r0
# define ra	$r1
# define tp	$r2
# define sp	$r3
# define a0	$r4
# define a1	$r5
# define a2	$r6
# define a3	$r7
# define a4	$r8
# define a5	$r9
# define a6	$r10
# define a7	$r11
# define t0	$r12
# define t1	$r13
# define t2	$r14
# define t3	$r15
# define t4	$r16
# define t5	$r17
# define t6	$r18
# define t7	$r19
# define t8	$r20
# define x	$r21
# define fp	$r22
# define s0	$r23
# define s1	$r24
# define s2	$r25
# define s3	$r26
# define s4	$r27
# define s5	$r28
# define s6	$r29
# define s7	$r30
# define s8	$r31

    .text
    .global _start
    .p2align 2

_start:
	lu12i.w        s0, 0x1c500 // table

	lu12i.w        s1, 0x0 // 0 ~ 65535
	lu12i.w        s2, 0x00010 // 65536
	ori            s7, zero, 0x10 // bitend

pre:
	lu12i.w        s3, 0x0 // cnt
	lu12i.w        s4, 0x0 // bit

	addi.w         s5, s1, 0 // tar

preloop:
	andi           s6, s5, 1 // tmp
	add.w          s3, s6, s3
	srli.w         s5, s5, 1
	addi.w         s4, s4, 1
	bne            s4, s7, preloop

	slli.w         s3, s3, 1
	sub.w          s3, s7, s3

	add.w          s6, s0, s1
	st.b           s3, s6, 0 
	
	bne            s1, s2, pre

	lu12i.w        a0, 0x1c200
	lu12i.w        a1, 0x1c400
	lu12i.w        a2, 0x1c400
	lu12i.w        a7, 0x0000F
	ori            a7, a7, 0xFFF

loop:
	ld.w           a3, a0, 0x0
	ld.w           a4, a0, 0x4
	addi.w         a0, a0, 0x8

	xor            a5, a3, a4
	srli.w         a3, a5, 16
	andi           a4, a5, a7
	add.w          a3, a3, s0
	add.w          a4, a4, s0
	ld.b           a3, a3, 0x0
	ld.b           a4, a4, 0x0
	add.w          a5, a3, a4
	st.w           a5, a2, 0x0
	addi.w         a2, a2, 0x4

	bne            a0, a1, loop

	lu12i.w        t0, 0x1f000
	ori            t1, zero, 0x7
	st.b           t1, t0, 0
    jirl zero, ra, 0

