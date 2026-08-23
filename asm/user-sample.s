# user-sample.s
# Build:
#   loongarch32r-linux-gnusf-gcc -nostdlib -Ttext 0x1c300000 user-sample.s -o user-sample.elf
#   loongarch32r-linux-gnusf-objcopy -O binary user-sample.elf user-sample.bin

    .text
    .global _start
    .p2align 2

_start:
    pcaddu12i   $t0, 0                 # t0 = PC
    st.b        $zero, $t0, 4          # write zero byte to data (0xdeadbeef → 0xdeadbe00)
    ld.b        $a0, $t0, 4            # load modified byte back into a0
spin:
    b           spin                    # infinite loop

    .p2align 2
data:
    .word       0xdeadbeef              # test data
