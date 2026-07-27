# MATRIX test data

## Generation
gen_matrix.py logic: seed=2026, 128x128 dim, 96x96 active

## Memory layout
- A:          0x1c400000 - 0x1c40ffff  (128x128 int, 64 KiB, row-major)
- B:          0x1c410000 - 0x1c41ffff  (64 KiB)
- C (result): 0x1c420000 - 0x1c42ffff  (64 KiB, RMW by test.S)
- C (expect): 0x1c430000 - 0x1c43ffff  (64 KiB, precomputed)

## Verification
Compare ExtRAM at 0x1c420000 with C_expected.bin
