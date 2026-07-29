# Fibonacci test data

## Program
`asm/supervisor/utility/fibonacci/fibonacci.S`

## Behavior
- Computes 8 Fibonacci numbers (F2..F9)
- Writes to ExtRAM at 0x1c400000

## Expected output (0x1c400000)
```
02 00 00 00  03 00 00 00  05 00 00 00  08 00 00 00
0D 00 00 00  15 00 00 00  22 00 00 00  37 00 00 00
```
