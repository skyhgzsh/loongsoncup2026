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
Use `FREQ=200000000 make fib` to exercise the RAM latency selected for the
200 MHz board configuration.

`make uart` independently verifies the UART byte-address contract: control
write at `+3`, status reads at `+5`, a gated TX start bit, RX data at `+0`,
and same-edge RX_READY clearing after a read.  The serial data path is
implemented by `async.v` (`async_transmitter`/`async_receiver`); under
`SIMU=1` each bit takes one simulation clock.

`make rbq` unit-tests the RBQ registered-output queue used on the ISU-to-LSU
request stream: fill/full backpressure, ordered drain, the same-cycle
push+pop corners (including count==1), and a randomized soak against a shadow
queue.  The bench itself uses a non-power-of-two depth (3) to exercise the
explicit wrap logic; the RBQ depth used by the CPU is set in
`src/soc/CPU.sv`.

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
make stream FREQ=200000000
make mixed  FREQ=200000000
make matrix FREQ=200000000
make crypto FREQ=200000000
```

## Standard supervisor end-to-end tests

These targets run the **unmodified** `CACHE_MODE=auto` supervisor kernel,
rather than a reset-vector copy of an individual loop.  The testbench loads
the normal supervisor image, sends the official UART `G <UTEST address>`
script over the serial wire, observes the supervisor's `0x06`/`0x07` timing
tokens, and compares the complete output image with the official generator's
reference data.

```bash
make supervisor-stream FREQ=200000000
make supervisor-mixed  FREQ=200000000
make supervisor-matrix FREQ=200000000
make supervisor-crypto FREQ=200000000
# or run the four cases in sequence
make supervisor-all FREQ=200000000
```

The CPU currently reports no L1 cache through `CPUCFG`; consequently, the
standard `auto` kernel takes its own direct-address/no-cache path.  This is
not the separately built `CACHE_MODE=uncache` kernel.  `SIMU=1` makes each
UART bit take one simulation clock so the serial exchange completes quickly;
it does not bypass the UART peripheral, supervisor initialization, shell, or
the workload itself.

## Decode and NPC audit

`make isa-decode-audit` exhausts all 16-bit BEQ/BNE/JIRL offsets at PC boundary
cases and checks the direct B/BL target cases. It verifies both IFU's predicted
`NPC` and the target reconstructed by the ISU redirect operands.

## Commit difftest

With `SIMU=1`, `CPU` exposes source-specific completion signals.
`commit_bse` and `commit_ext` report BaseRAM/ExtRAM writes, `commit_urt`
reports UART writes, and `commit_wbu` reports WBU completions. RAM/UART reads
are reported by WBU after their response reaches writeback. The `commit_nul`
port is currently retained only as an inactive compatibility placeholder;
instructions whose destination is `r0` still execute and complete through
their normal ALU/MUL-to-WBU path. `FuBju` remains a decode/control class, but
its execution result is produced by ALU rather than a separate BJU module.

The testbench writes a ten-field commit record when `+COMMIT_TRACE=PATH` is
present.  The emulator writes the same record format with
`--commit-trace PATH`.  `compare_commit.py` keeps a 32-entry ring buffer keyed
by `cntr`: commits below `N` or at/above `N + 32` are rejected, and the
emulator advances only after the current head is present.

Example for Fibonacci:

```
make -C sim FREQ=200000000 fib
make -C sim FREQ=200000000 run \
  ARGS="+BSE_HEX=build/fib.mem +CYCLES=10000 +CHECK_FIB \
        +COMMIT_TRACE=build/fib.rtl.commit"
make -C emu
(cd emu && ./build/la32r-emu tests/fib.test \
  --max-cycles "$(wc -l < ../sim/build/fib.rtl.commit)" \
  --commit-trace build/fib.emu.commit)
python3 sim/compare_commit.py sim/build/fib.rtl.commit \
  emu/build/fib.emu.commit --window 32
```

## Konata traces

Both CPU testbenches accept `+KONATA_TRACE=PATH`. `KonataTrace.sv` samples the
`Commit_t` attached to every pipeline register on every RTL clock. The trace
therefore includes IFU's predicted `NPC`, ISU/FU stages, each explicit SKD
buffer entry, the two internal MUL stages, SRAM/UART activity, and WBU. The
ordinary unit stages use `U + module`: `UF`, `US`, `UA`, `UL`, `UB`, `UE`,
and `UU`. The module letters mean IFU=`F`, ISU=`S`, ALU=`A`, MUL=`M`,
LSU=`L`, BSE=`B`, EXT=`E`, URT=`U`, and WBU=`W`. Skid stages use
`S + source + destination`: `SFS`, `SSA`, `SSM`, and `SWS`.  The ISU-to-LSU
request stream is an RBQ whose waiting slots appear under one `QSL` stage
(one lane per slot, up to 8 slots regardless of the configured depth).  The
WBU-to-ISU skid is represented by `SWS`; there is no direct
FU-to-WBU skid buffer between an execution unit and WBU; those direct paths use the normal
`RAW/RMW/RLW` register stages. MUL's cycle stages are `UM0/UM1/UM2`. Normal FU-to-WBU registers use
`R + source + W`: `RAW`, `RMW`, and `RLW`; the
WBU-to-ISU completion point uses `UW`. When `UW` and an `R*W` lane are visible
in the same cycle, the aggregator keeps `UW`, so `UW` covers the register
stage for that cycle. The extra skid entry is emitted as a separate `S**` stage;
the normal SKD register is represented by its downstream unit stage. Empty cycles are
encoded as one accumulated `C` delta, so long memory stalls do not produce one
log line per cycle. A redirect retires all younger live instructions with
`R ... 1` (flush), while physical completion uses `R ... 0`.

RTL logging uses periodic cycle samples. By default `+KONATA_PERIOD=200000`
records the first `+KONATA_SAMPLE=200` cycles in every 200000-cycle period.
Instructions still in flight at a sample boundary receive a
`sample=truncated` detail and are removed from that sample; the next sample
reconstructs all currently visible pipeline entries from their `Commit_t`
lanes. The simple LA32R `asm=` disassembly is emitted first, followed by `PC`,
the raw `inst=xxxxxxxx`, and predicted `pred_NPC`. Unsupported words are shown
as `.word 0x...`.

The instruction-step emulator also accepts the corresponding
`--konata-trace`, `--konata-start`, and `--konata-count` options. Its log is a
functional reference trace; only the RTL testbench log represents physical
cycle spacing and SKD occupancy. It emits register dependency `W` records, and
an instruction writing `r0` is still present without becoming a dependency
producer. Each emulator instruction carries a `model=functional-step` detail
label so it cannot be mistaken for the RTL pipeline log.

Generate matched supervisor-workload traces for all four tests:

```
make -C sim konata-all FREQ=200000000
make -C emu konata-all
```

Override the RTL sampling cadence with `KONATA_PERIOD` and `KONATA_SAMPLE`.
The emulator retains its independent instruction-count
`KONATA_START`/`KONATA_COUNT` window because it has no RTL cycle model. Gzip
logs are written to `sim/build/konata/*.rtl.konata.gz` and
`emu/build/konata/*.emu.konata.gz`, both of which can be opened directly by
Konata.
