# CryptoNight test data

## Generation
gen_cryptonight.c: a=0xdeadbeef, b=0xfaceb00c, n=0x100000

## Memory layout
- Workspace: 0x1c400000 - 0x1c5fffff  (2 MiB, 2097152 bytes)
- Test fills pad[k]=k then runs 0x100000 iterations of RMW

## Verification
Compare ExtRAM at 0x1c400000 with expected.bin
