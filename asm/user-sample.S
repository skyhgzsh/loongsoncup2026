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
    lu12i.w        a0, 0x1c200 // src start
    lu12i.w        a1, 0x1c400 // src end
    lu12i.w        a2, 0x1c400 // dst start
loop:
	beq a0, a1, loopend

	ld.w        t0,a0,0x00
    ld.w        t1,a0,0x04
	addi.w      a0,a0,0x08

	xor         t0,t1,t0
	srli.w      t1,t0,16

	and         t2,t0,t1
	xor         t3,t0,t1
	slli.w      t2,t2,1

	st.w        s0,a2,0x00
	addi.w      a2,a2,0x04

	b           loop
loopend:
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
    jirl zero, ra, 0

