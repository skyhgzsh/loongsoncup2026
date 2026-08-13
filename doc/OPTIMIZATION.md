# Optimization log

This file records the performance experiments for `src/soc` so later
iterations do not repeat paths that were already measured.

## Metric

The official score is the sum of the four supervisor workload cycles divided
by the operating frequency, plus 5 ms for real UART/board differences:

- stream
- matrix
- crypto
- mixed

Timing is checked with the untouched `run_vivado/flow` scripts in Vivado
2019.2.  A design is valid only when the timing summary WNS >= 0.

## Baseline history

| Version | Cycles | Freq | Time | WNS | Notes |
|---|---|---|---|---|---|
| Initial 188.5 MHz | 49,643,369 | 188.5 | 268.4 ms | +0.033 | HEAD `9297055` |
| Fast SRAM response | 46,747,427 | 188.5 | 253.0 ms | -0.041 | fails timing |
| Fast response 182 MHz | 46,747,427 | 182.0 | 261.9 ms | +0.024 | accepted baseline |
| Fast response 181.1 MHz | 46,060,528 | 181.1 | 259.3 ms | +0.078 | single hold slot |
| Current: two-entry SRAM buffer | 45,392,629 | 179.6 | 257.7 ms | +0.073 | committed `7e15c0b` |

Current per-workload cycles at 179.6 MHz:

- stream: 4,719,933
- matrix: 8,786,112
- mixed: 427,744
- crypto: 31,458,840

## Confirmed changes

1. `RAM.sv`: read responses are presented combinationally on the SRAM's last
   cycle.  A one-cycle-early response removes one register from the load-to-use
   path; `rsp_state` remains as a holding slot when the consumer is busy.
2. `RAM.sv`: two-entry request FIFO for memory requests.  This lets the LSU
   issue slot free while the SRAM controller is busy.  Implemented with
   explicit fixed-index registers (`hold_valid`, `hold1_valid`) because
   Vivado 2019.2 removes array/variable-index FIFO registers.
3. `thinpad_top.v`: explicit named port connections for tool compatibility.

## Attempted and rejected

- **Multi-entry LSU request queue**: helped matrix (10.14M -> 8.78M), but the
  added muxes and placement pressure pushed the BPU -> ALU -> WBU path over
  the timing limit.
- **Per-domain LSU slots (BSE/EXT/URT)**: stream reached IPC 1.0
  (3,932,288), but 175-185 MHz sweep had no positive WNS (best -0.085 ns).
- **EXT-only slot + BSE/URT combinational pass**: stream deadlocked; reverted.
- **Combinational store-data forwarding**: stream IPC 1.0 in simulation, but
  it places a combinational ALU/store mux into the SRAM write-data path;
  175-190 MHz sweep had no positive WNS.
- **Two-stage DSP multiply**: crypto gained one cycle per iteration, but the
  DSP48 A->PCOUT cascade fails timing (-1.216 ns).
- **BPU output registered-direct (BPU -> comb bypass -> register -> XIU)**:
  stream timed out; the current single-issue RFU/BPU boundary livelocks.
- **RFU operand pre-selection for link ops**: no net timing gain.
- **Zero-width RFU link-operand override (PC/4 pre-selected, JIRL target in
  PC field)**: functional, but 179.6 MHz WNS dropped from +0.073 to -0.213;
  reverted.
- **16-entry direct-mapped ExtRAM cache**: A-load reuse reduced matrix to
  8.12M cycles, but the final result was corrupted (C[2] mismatch); response
  arbitration and coherence need more work.  Reverted; revisit with a cleaner
  response merge and per-line dirty/forwarding tracking.
- **RRU WBU register removal**: WNS -0.430 ns.
- **MAX_FANOUT, keep_hierarchy, LOC, pblock**: all made placement worse.

Frequency scans show the timing/placement result is strongly non-monotonic.
The native clock is often the best operating point; every MMCM regeneration
reseeds placement.

## Current bottlenecks

1. Crypto is a serial dependency chain (~30 cycles/iteration) on a
   single-issue pipeline; renaming removes WAW/WAR but not RAW.  Real gains
   require out-of-order issue or dual issue.
2. Matrix is almost at the SRAM throughput wall (13 accesses per 4-element
   group, 3 SRAM cycles each).  Further gains require a write-through cache
   or store-to-load forwarding for the C accumulator row and the repeated A
   load.
3. Stream is 6 cycles/iteration (IPC 0.83) in the timing-valid design.  IPC
   1.0 needs a store buffer that does not block the next BaseRAM load; every
   implementation so far either breaks timing or livelocks.

## Next steps

- Shorten the BPU -> ALU -> WBU result-mux tail to recover timing margin.
- Implement a small ExtRAM write-through cache for matrix C/A reuse.
- Revisit a register-bounded store buffer for stream IPC 1.
- Re-run the official frequency sweep for every candidate and only accept
   WNS >= 0.07 ns for hardware safety.
