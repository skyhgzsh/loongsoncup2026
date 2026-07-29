# MIXED test data

## Generation
gen_mixed.py: INIT_XOR=0x9E37, WORD_COUNT=0x4000, STRIDE_ITERS=0x2000

## Memory layout
- Source:      0x1c500000 - 0x1c50ffff  (64 KiB, RMW)
- Destination: 0x1c510000 - 0x1c51ffff  (64 KiB)
- Signature:   0x1c520000               (20 bytes)

## Verification
Compare ExtRAM at 0x1c500000 with expected.bin
Signature at 0x1c520000 should match expected.sig
