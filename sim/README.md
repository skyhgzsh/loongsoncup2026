# CPU Verilator simulation

This directory simulates `CPU` directly.  It contains two asynchronous,
word-addressed SRAM models matching the BaseRAM and ExtRAM interfaces exposed
by `CPU`; it does not depend on the board-level `thinpad_top` testbench.

```bash
cd sim
make lint
make run ARGS="+BSE_HEX=path/to/base.mem +CYCLES=10000"
make uart
```

`BSE_HEX` and `EXT_HEX` are `$readmemh`-compatible little-endian 32-bit word
files.  The existing converter can create one from a binary:

```bash
python3 ../asm/supervisor/utility/bin_to_mem.py input.bin build/input.mem --format hex
```

## Direct Fibonacci smoke test

```bash
make fib
```

The target converts `asm/supervisor/kernel/build/fib.bin`, loads it at the
reset PC (`0x1c000000`), and checks ExtRAM words 0--7 against
`2, 3, 5, 8, 13, 21, 34, 55`.  The binary is linked at `0x1c300000`, but this
small program uses only PC-relative branches and absolute ExtRAM addresses, so
it is valid when loaded at the reset PC for this direct smoke test.

Use `TRACE=1 make fib` to write `build/cpu.vcd`.
Use `FREQ=333333000 make fib` to exercise the RAM latency selected for a
333.333 MHz CPU configuration.

`make uart` independently verifies the UART byte-address contract: control
write at `+3`, status reads at `+5`, a gated TX start bit, RX data at `+0`,
and same-edge RX_READY clearing after a read.

## STREAM copy test

```bash
make stream
```

This builds a reset-vector version of the supervisor's `UTEST_STREAM` loop,
then uses the official STREAM generator to place its 3 MiB input in BaseRAM at
`+0x0010_0000`.  The test compares all 786432 ExtRAM result words with that
source image.  The testbench stops when the benchmark's completion-marker RAM
transaction retires and reports that cycle count; `STREAM_CYCLES` is only a
timeout.

## MATRIX, MIXED, and CryptoNight

```bash
make matrix
make mixed
make crypto
```

These are reset-vector variants of the corresponding supervisor `UTEST_*`
loops.  Their loop bodies are unchanged; only the shell return is replaced by
a completion marker.  MATRIX and MIXED use their official Python generators.
CryptoNight uses its official C reference generator and keeps the 2 MiB
reference in the unused upper half of BaseRAM.  Each target compares the full
result image after completion.  The `*_CYCLES` variables are safety timeouts,
not reported performance figures.

For the target configuration, use for example:

```bash
make stream FREQ=333333000 STREAM_CYCLES=40000000
make mixed  FREQ=333333000
make matrix FREQ=333333000
make crypto FREQ=333333000
```

## Standard supervisor end-to-end tests

These targets run the **unmodified** `CACHE_MODE=auto` supervisor kernel,
rather than a reset-vector copy of an individual loop.  The testbench loads
the normal supervisor image, sends the official UART `G <UTEST address>`
script over the serial wire, observes the supervisor's `0x06`/`0x07` timing
tokens, and compares the complete output image with the official generator's
reference data.

```bash
make supervisor-stream FREQ=333333000
make supervisor-mixed  FREQ=333333000
make supervisor-matrix FREQ=333333000
make supervisor-crypto FREQ=333333000
# or run the four cases in sequence
make supervisor-all FREQ=333333000
```

The CPU currently reports no L1 cache through `CPUCFG`; consequently, the
standard `auto` kernel takes its own direct-address/no-cache path.  This is
not the separately built `CACHE_MODE=uncache` kernel.  `SIMU=1` makes each
UART bit take one simulation clock so the serial exchange completes quickly;
it does not bypass the UART peripheral, supervisor initialization, shell, or
the workload itself.

## Commit difftest

With `SIMU=1`, `CPU` exposes five completion sources: `commit_bse` and
`commit_ext` for BaseRAM/ExtRAM writes, `commit_urt` for UART writes,
`commit_nul` for `FU_NUL`, and `commit_wbu` for WBU completions.  RAM/UART
reads are reported by WBU after their response reaches writeback.

The testbench writes a ten-field commit record when `+COMMIT_TRACE=PATH` is
present.  The emulator writes the same record format with
`--commit-trace PATH`.  `compare_commit.py` keeps a 32-entry ring buffer keyed
by `cntr`: commits below `N` or at/above `N + 32` are rejected, and the
emulator advances only after the current head is present.

Example for Fibonacci:

```
make -C sim FREQ=125000000 fib
make -C sim FREQ=125000000 run \
  ARGS="+BSE_HEX=build/fib.mem +CYCLES=10000 +CHECK_FIB \
        +COMMIT_TRACE=build/fib.rtl.commit"
make -C emu
(cd emu && ./build/la32r-emu tests/fib.test \
  --max-cycles "$(wc -l < ../sim/build/fib.rtl.commit)" \
  --commit-trace build/fib.emu.commit)
python3 sim/compare_commit.py sim/build/fib.rtl.commit \
  emu/build/fib.emu.commit --window 32
```
