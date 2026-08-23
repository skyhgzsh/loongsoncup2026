# user-sample.s
# Build:
#   loongarch32r-linux-gnusf-gcc -nostdlib -Ttext 0x1c300000 user-sample.s -o user-sample.elf
#   loongarch32r-linux-gnusf-objcopy -O binary user-sample.elf user-sample.bin

	.section .text
    .p2align 2

    /*  Simple test program
     *  Write integer 1 to register a0
     */
UTEST_SIMPLE:
    lu12i.w        a0, 0x1c200 // src start
    lu12i.w        a1, 0x1c400 // src end
    lu12i.w        a2, 0x1c400 // dst start
loop:
	beq a0, a1, loopend

	ld.w        t0,a0,0x00
    ld.w        t1,a0,0x04
    ld.w        t2,a0,0x08
    ld.w        t3,a0,0x0c
    ld.w        t4,a0,0x10
    ld.w        t5,a0,0x14
    ld.w        t6,a0,0x18
    ld.w        t7,a0,0x1c
	addi.w      a0,a0,0x20

	mul         s0,t0,t1
	mul         s1,t2,t3
	mul         s2,t4,t5
	mul         s3,t6,t7
	st.w        s0,a2,0x00
    st.w        s1,a2,0x04
    st.w        s2,a2,0x08
    st.w        s3,a2,0x0c
	addi.w      a2,a2,0x10

	ld.w        t0,a0,0x00
    ld.w        t1,a0,0x04
    ld.w        t2,a0,0x08
    ld.w        t3,a0,0x0c
    ld.w        t4,a0,0x10
    ld.w        t5,a0,0x14
    ld.w        t6,a0,0x18
    ld.w        t7,a0,0x1c
	addi.w      a0,a0,0x20

	mul         s0,t0,t1
	mul         s1,t2,t3
	mul         s2,t4,t5
	mul         s3,t6,t7
	st.w        s0,a2,0x00
    st.w        s1,a2,0x04
    st.w        s2,a2,0x08
    st.w        s3,a2,0x0c
	addi.w      a2,a2,0x10

	b           loop
loopend:
    jirl $zero, $ra, 0

