# STREAM test data

## Pattern
mem[addr] = addr + 0x300000 (32-bit, little-endian)

## Memory layout
- Input:  0x1c100000 - 0x1c3fffff  (BaseRAM, 3 MiB)
- Output: 0x1c400000 - 0x1c700000  (ExtRAM, 3 MiB, after copy)

## Verification
For each word at ExtRAM offset i:
  expected = (0x1c100000 + i*4) + 0x300000
  actual   = mem[0x1c400000 + i*4]
