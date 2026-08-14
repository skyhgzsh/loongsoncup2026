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
| 1 MiB ExtRAM cache (bit planes + 4-way) | 43,300,000 | 179.6 | 246.1 ms | fails timing | simulation verified |

Current per-workload cycles at 179.6 MHz:

- stream: 4,719,933
- matrix: 8,786,112
- mixed: 427,744
- crypto: 31,458,840

With the 1 MiB ExtRAM cache (simulation, all supervisor tests passing):

- stream: 4,718,719
- matrix: 7,720,492
- mixed: 385,679
- crypto: 30,407,389

## Confirmed changes

1. `RAM.sv`: read responses are presented combinationally on the SRAM's last
   cycle.  A one-cycle-early response removes one register from the load-to-use
   path; `rsp_state` remains as a holding slot when the consumer is busy.
2. `RAM.sv`: two-entry request FIFO for memory requests.  This lets the LSU
   issue slot free while the SRAM controller is busy.  Implemented with
   explicit fixed-index registers (`hold_valid`, `hold1_valid`) because
   Vivado 2019.2 removes array/variable-index FIFO registers.
3. `thinpad_top.v`: explicit named port connections for tool compatibility.

4. `EXT.sv`: 64 KiB direct-mapped write-through cache for ExtRAM data
   requests.  One line is one 32-bit word plus a 2-bit tag and a valid bit
   (35 bits).  The index is word[13:0], so the A/B/C matrix regions (64 KiB
   apart) land in disjoint blocks and never thrash; sixteen BRAM36s and a
   16:1 select keep the hit decision in one cycle after the array read.
   Semantics: `ldw` hits answer in one cycle; misses are fetched from SRAM
   and the line is saved; `ldb`/`stb` invalidate their line and go through
   SRAM; `stw`
   writes through to SRAM and saves the line.  Stores always complete at the
   SRAM write-done commit, so the cache never changes store ordering.  A
   depth-2 FIFO matches SRAM read responses to the line each allocates, with
   a dirty bit that suppresses an allocation when a store or byte access
   touched the same line while the read was in flight.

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
- **1 MiB cache, first implementation**: matrix passed the functional check
  only after fixing two issues.  (1) The hit/miss decision was recomputed
  every cycle from the single read register `rd_line`; while a miss waited
  for a free SRAM slot, the next request's lookup overwrote `rd_line` and the
  miss turned into a spurious hit on the wrong line.  The decision is now
  latched one cycle after issue (`pending_resolved`/`pending_hit_q`) and
  never re-evaluated.  (2) The tag must cover the whole word address; the
  earlier 16-entry experiment aliased the four words of a group.
- **1 MiB ExtRAM cache, full exploration**: functional in simulation
  (43.30M cycles total with the speculative-read/abort front end, -4.6%
  vs baseline) but does not close timing.  Iterative fixes moved the
  worst path: block-based storage -7.4 ns (256:1 read select) -> 35 bit
  planes -3.6 ns (alloc write from the SRAM-side response register to 280
  BRAMs) -> posted alloc write -2.5 ns (write enable fanout) -> 4-way
  split by word[1:0] + reset-free write enables -2.4 ns (decision ->
  abort -> SRAM controller) -> registered decision (RESOLVE_AGE=1)
  -1.6 ns, where the worst path is the *baseline's own* IFU -> SRAM
  request path, lengthened by the 280-BRAM placement pressure.  The
  achievable frequency (~153 MHz at -1.6 ns) is below the ~172 MHz
  break-even against the baseline, so the cache is a net loss and was
  reverted.  Conclusion: a 1 MiB cache (280 BRAM36s, 76% of the device)
  perturbs the marginal baseline placement too much at 179.6 MHz on this
  part; a timing-closing cache would need a much smaller array, which
  loses the crypto hit rate and nets roughly zero.
  Correction (measured later): the 43.30M cycle figure belongs to the
  RESOLVE_AGE=0 variant, while the timing-closing RESOLVE_AGE=1 variant
  registers the hit decision one cycle late.  On AGE=1 a hit answers at
  the same 3-cycle latency as a miss and its abort saves only one SRAM
  cycle, so the cache machinery is a net *cycle loss*: stream 4,718,719,
  matrix 9,270,499, mixed 424,259, crypto 31,980,058 (total 46,393,535,
  +2.2% over the 45,392,629 baseline).  The two variants cannot be mixed:
  AGE=0 has the cycle win but WNS -2.374, AGE=1 has WNS -1.620 but loses
  cycles; either way the 1 MiB cache is a loss at every frequency.
- **1 MiB cache, 8-way split + INITING walk (in progress)**: the AGE=0
  worst path was the 64K x 1 valid/tag planes, which Vivado implements as
  two BRAM36s chained through the slow cascade-in mux (2.5 ns prop on the
  worst path).  Splitting by word[2:0] into eight sub-caches makes each
  valid/tag plane a single 32K x 1 BRAM36 with no cascade, and the hit
  decision keeps AGE=0 (2-cycle hits, early abort).  The reset
  invalidation is a proper INITING state machine as suggested: walk 32K
  rows clearing all eight valid planes in parallel while SRAM requests
  are still served (hits are gated during the walk), then WORKING.  A
  strict INITING that blocks XIU requests for the whole walk breaks
  short ExtRAM-touching tests (fib checks at cycle 10000) and costs mixed
  ~15%; the non-blocking walk only costs mixed +9K cycles (~50 us).
  Cycles measured: stream 4,718,719, matrix 7,726,570, mixed 395,001,
  crypto 30,407,389 (total 43,247,679, -4.73%).  A per-line epoch bit
  that toggles on reset was considered instead of the walk but is unsafe:
  after one toggle every never-filled line (gen=0) looks valid and can
  false-hit; a correct scheme needs a multi-bit epoch and extra BRAMs.
  First build attempt failed badly (WNS -6.239): writing the walk and the
  normal fill as two separate `if` branches makes Vivado reject the
  `ram_style="block"` attribute and infer all eight valid planes as
  distributed RAM (4096 RAM128X1D), whose MUXF7/MUXF8 read tree and
  high-fanout write decode explode routing (10 logic levels, 8.9 ns
  route on the worst path).  The write must stay a single merged port
  (`we = INITING || fill`, muxed address/data) exactly as the earlier
  4-way INITING walk did.  A second build additionally registers the
  IFU request port inside EXT (a one-slot hold) so the previously
  critical IFU -> SRAM mux path becomes register-local; the port is
  unused in the supervisor flow, so this costs no cycles.
  Second build (merged write + IFU hold): WNS -2.426.  The cascade is
  gone (valid read is a direct BRAM DOBDO, 2.1 ns), and the worst path is
  now the AGE=0 decision loop again: BRAM valid -> compare -> abort ->
  fifo shift mux -> req_ce_n IOB (5 LUT levels, 4.5 ns route).  The fix
  is to register only the abort into the SRAM controller (abort_q) while
  the FIFO still drops the speculative entry and the hitq answer stay on
  the combinational decision: the hit stays 2 cycles and the loop splits
  into two register-to-register segments.  All four workloads measure
  identically (43,247,679), so the register costs no cycles.  Third
  build (split abort): WNS -1.704; the worst path moved to the store
  cache write-enable chain (LSU request register -> store_accept ->
  wr_en -> 280 BRAM ENARDEN, 85% route).  Next iteration routes every
  cache update (fill/store/invalidate) through a two-slot posted-write
  queue whose head register sits next to the BRAMs; a store push is never
  dropped while an alloc push may be, and a dirty head is discarded
  without writing.  All four workloads still measure identically, so the
  queue costs no cycles.  Fourth build: WNS -1.129; the worst path became
  the combinational hit decision feeding the FIFO dirty/valid update
  (valid BRAM -> compare -> fifo_drop -> fifo2_dirty, 60% route).  The
  fix is to register the whole FIFO control: the speculative entry is
  pushed one cycle after issue (registered push data) and dropped one
  cycle after the hit decision (the existing abort_q), so the BRAM read
  only feeds the hitq/abort registers.  All four workloads again measure
  identically.  Fifth build in progress.
  Fifth build (registered fifo control): WNS -1.041, and the failing
  endpoints now include the baseline's own BSE SRAM I/O and RRU freelist
  paths - the 280-BRAM array tips the whole marginal placement, not just
  the cache paths.  Conclusion: a 1 MiB cache cannot close at 179.6 MHz
  on this part even with a fully registered hit/abort/write pipeline.
  Resized to 256 KiB (two sub-caches, 74 BRAMs): matrix keeps the full
  benefit (A/B/C 64 KiB regions sit disjoint in index word[15:0],
  7,726,568 cycles), but crypto hits fall to 25% (257,935) and total is
  44,832,323 (-1.2%): per-miss machinery overhead (~0.5 cyc) outweighs
  the sparse hits.  Fit gives crypto hit rate ~H/(H+O) break-even at
  ~22%, so 512 KiB (~50% hit rate, 144 BRAMs) is the better cycle point;
  the 256 KiB build is kept as the timing probe.  Sixth build in
  progress.
  Sixth build (256 KiB): WNS -0.312; the IFU -> req_wdata residue was one
  missed `ram_xiu_req_ready` that still used the combinational
  IFU_RAM_valid.  Seventh build (that gate on the registered ifu_valid):
  logic estimate +0.274 -> WNS -0.665 after routing, worst in the
  posted-write queue's push mux and the pending registers.  Moving the
  store/invalid cache writes onto the SRAM-side registered request fields
  (first cycle of the store's SRAM access) and writing fills directly at
  the response pop removed the write queue entirely: the SRAM
  serialization itself guarantees the program-older write reaches the
  plane first, so no queue or dirty suppression is needed.  A subtle
  bug in the first attempt (slicing the [ADDR_SUB_H:ADDR_SUB_L] word
  vector at [IDX_W-1:0] instead of [IDX_W-1+ADDR_SUB_L:ADDR_SUB_L],
  which silently dropped the low two address bits and corrupted matrix)
  is fixed; all four workloads pass with the same 44,832,323 cycles.
  Eighth build in progress.
  Eighth build (direct writes, no queue): WNS -0.9 post-route; removing
  the posted queue re-introduced the combinational SRAM-response ->
  BRAM write-enable paths the queue had been added to hide.  Ninth
  attempt restores the two-slot queue but captures the store push from
  the registered SRAM request fields at req_cyc==0 (IOB registers next to
  the planes) instead of the far LSU request register, so both push
  sources are register-local; SRAM serialization keeps queue order equal
  to program order.  All four workloads still pass (44,832,563 cycles).
  Ninth build in progress.
  Ninth build (hybrid queue): WNS -0.403.  Across the 256 KiB variants the
  worst path oscillates between the pending/hitq registers, the write
  queue, and the baseline's own XIU ALU path: 74 BRAMs plus the cache
  control still perturb the marginal baseline by roughly 0.3-0.7 ns, and
  the 256 KiB version needs WNS >= -0.07 ns to beat the 257.7 ms baseline
  (its cycles only save -3.1 ms).  The 1 MiB version, with all the
  structural fixes, reaches -1.04 ns but its 280 BRAMs tip multiple
  baseline paths at once.  Net conclusion for the cache direction: on
  this part at 179.6 MHz the baseline sits so close to the timing wall
  that any BRAM cache that carries the crypto working set cannot close;
  a timing-closing array is too small to earn its cycles back.  All cache
  variants were reverted; the committed design remains the 179.6 MHz
  two-entry-buffer baseline (45,392,629 cycles, 257.7 ms, WNS +0.073).
- **RAU skid stage removal (aborted)**: started (RAU_SKD state and skid
  registers deleted, RAU_REG absorb), but was aborted before lint/sim when
  the ExtRAM-cache investigation resumed; every previous stage-removal
  attempt cost ~1.3 ns for <=0.1% cycles, so the upside is minimal.
- **RRU WBU register removal**: WNS -0.430 ns.
- **MAX_FANOUT, keep_hierarchy, LOC, pblock**: all made placement worse.
- **Register-bounded store buffer (LSU)**: a 1-entry store buffer plus a
  split ready (stores wait on the buffer, loads on the request slot, the XIU
  picks by the instruction type) so a store's pending write data no longer
  blocks the following load.  Stream dropped 4,718,719 -> 4,325,504
  (-8.3%, ~5.5 cycles/iteration) with the other workloads essentially
  unchanged (total -0.82%).  The added logic, however, perturbed the
  baseline's marginal placement: 179.6 MHz WNS went from +0.073 to -0.599,
  so the achievable frequency falls below the break-even and the version
  was reverted.  Same lesson as the cache: the baseline sits at the timing
  wall and any added logic tips it over.
- **BPU stage removal (RFU -> XIU direct, combinational bypass)**: the
  functional result was correct and the cycles dropped 0.10% (the mixed
  -3.2%), but the RFU -> XIU -> ALU -> WBU path became one long
  combinational block: 179.6 MHz WNS went from +0.073 to -1.285, so the
  stage was restored.  The pipeline registers are the timing structure;
  removing any of them trades ~1.3 ns for ~0.1% cycles.
- **Younger-first issue (BPU reg+skd, 4.3)**: issue the skid entry first
  when the older entry blocks on its operands and the younger is ready,
  independent and neither is a memory/branch operation.  Functionally
  correct but the workloads' RAW chains are too tight: the total cycles
  moved only -0.01%.  The selection muxes/compares on the issue path cost
  -2.47 ns at 179.6 MHz (1246 failing endpoints), so it was reverted.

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

## Simplified 1 MiB ExtRAM cache with INITING state machine (in progress)

Restarted the ExtRAM cache direction from the baseline two-entry SRAM buffer
with a deliberately minimal control path, and moved the reset invalidation to
a proper INITING state machine as suggested:

- After reset EXT enters INITING and walks all 32K rows once, clearing the
  valid plane of all eight sub-caches in parallel.  While INITING the SRAM
  pins stay idle and the XIU port reports not-ready, so no request can reach
  a half-initialized cache.  The pin registers carry power-up INIT values
  (CE/WE/OE high, BE all ones) so the asynchronous SRAM sees idle controls
  even before the first clock edge - this also fixes a phantom write to
  ExtRAM word 0 that the old SIMU `initial` block in RAM.sv used to mask.
- Every XIU request goes through a two-entry unified FIFO in program order
  (a load can never overtake an older store).  The request that will be at
  the head next cycle is staged into `iss_*` registers inside the same
  always_ff as the FIFO pop, and both the SRAM issue path and the
  speculative BRAM read consume those registers.  This keeps the 2-cycle
  hit decision from racing the FIFO pop under Verilator's NBA evaluation
  order (a direct-from-input issue path was measured to corrupt matrix
  because the LSU handshake updates the request in the same edge).
- A word load issues its speculative read the same cycle it leaves the
  head; one cycle later the lookup decides.  Hit answers one cycle later
  and the registered abort cancels the SRAM read.  Miss completes at the
  baseline 3-cycle read latency, the line is filled from the response, and
  the next request is held one extra cycle so the fill never races the
  next request's address switch.  Stores write through and refresh the
  line from the registered SRAM-side fields; byte loads and byte stores
  invalidate their line.
- Only one load is in flight (a single hit queue and the SRAM response are
  the whole answer path, no pending ages), and the IFU port is tied off.

Functional fixes found on the way: the speculative read row must be sliced
from the byte address (`addr[19:5]`, i.e. word[17:3]) rather than from the
word address, and the staged request must carry the full `XIU_LSU_t` (a
`data_t` stage silently turned every word load into a byte load).

Measured at 179.6 MHz (bare metal, reset-to-stop includes the 32K-cycle
INITING walk; the official supervisor TIMER interval excludes it):

| Workload | Supervisor interval | Baseline | Hit rate |
|---|---|---|---|
| stream | 4,719,920 | 4,719,933 | n/a (stores only) |
| matrix | 8,366,767 | 8,786,112 | 98% |
| mixed | 415,444 | 427,744 | 100% |
| crypto | 32,507,013 | 31,458,840 | 50% |
| total | 46,009,144 | 45,392,629 | |

With every request staged through the FIFO the cache is a net cycle loss
(+1.36%): matrix/mixed win, but crypto's serial chain is neutral on hits
(2-cycle hits cancel 4-cycle misses) and pays the empty-FIFO +1-cycle
staging on nearly every request.

Follow-up: a store needs no speculative lookup, so it can issue straight
from the XIU request input when the queue is empty and the port is idle.
The store-side capture reads the pre-edge input value (unlike the BRAM read
port, which evaluated late and corrupted matrix in the earlier direct-load
attempt), so the path is race-free in simulation.  Removing the store-side
staging recovers the store-burst latency:

| Workload | Supervisor interval | Baseline |
|---|---|---|
| stream | 4,719,919 | 4,719,933 |
| matrix | 8,154,798 | 8,786,112 |
| mixed | 411,349 | 427,744 |
| crypto | 31,458,436 | 31,458,840 |
| total | 44,744,502 | 45,392,629 |

The four-workload total is now -1.43% vs baseline, so the simplified
1 MiB cache is a cycle win (break-even frequency ~177 MHz).  The timing
build for this control is in progress; the earlier full speculative-FIFO
design (43,247,679 cycles) recovered ~2.7M more cycles, mostly crypto,
but its pending-age/write-queue control and 280-BRAM placement failed
timing.

Timing result (179.6 MHz, this simplified control): WNS -1.623 ns, TNS
-1882 ns.  The worst path is the SRAM controller's own req_cyc ->
req_wdata register pair (5 logic levels, 86.6% route), i.e. the 280
BRAM36s (77% of the device) displace the marginal baseline placement
rather than the cache decision itself.  Achievable frequency is roughly
179.6 * 5.568 / (5.568 + 1.623) = 139 MHz, far below the 177 MHz
break-even, so the 1 MiB cache is a net loss at every frequency - the
same conclusion as the full speculative design.  Two more probes were
made and reverted: (1) removing the +1-cycle miss gate with a 1 ns access
delay on the SRAM model recovered only ~21K cycles (crypto's dependency
stalls already hide that cycle), and (2) a direct issue path for loads
races the LSU handshake in Verilator and corrupts matrix.  The cache
direction is reverted back to the 179.6 MHz two-entry-buffer baseline;
the merged-write INITING state machine and store-direct issue remain
recorded here for any future smaller-cache revisit.

## Follow-up on the store buffer and the ALU path

- **Store buffer re-applied (190602 snapshot)**: cycles stream 4,325,504
  (-8.3%), matrix 8,812,542 (+0.3%), mixed 426,628, crypto 31,457,521
  (total 45,022,195, -0.82%); WNS re-measured at -0.599, exactly as
  recorded.  The failing path is the BPU -> ALU -> WBU chain: the BPU
  operand bypass mux (byp select) feeds the 32-bit adder and then the
  link/result muxes into the XIU WBU skid, 12 logic levels with a 3.8 ns
  fanout-heavy route.  The combinational bypass is load-bearing: it gives
  the 1-cycle RAW handoff crypto depends on, and registering it (the
  earlier "BPU output registered-direct" attempt) livelocks when an entry
  becomes ready in the same cycle it is issued.
- **Carry-select adder for add/sub/slt**: low 16 bits produce the carry
  into bit 16 while both upper-half sums run in parallel and are selected
  by that carry; the signed compare uses the overflow-safe identity
  a < b = ~(a31 ^ b31 ^ c31) with c31 the two's-complement carry out, so
  SLT keeps the short chain too (an earlier "sign of the difference"
  version was wrong for a positive minus b negative and shifted several
  workloads by ~1.2K cycles).  Functionally correct and cycle-neutral in
  simulation, but synthesis/placement perturb the marginal baseline:
  the extra upper-half adder and 32-bit select mux moved 179.6 MHz WNS
  from +0.073 to -0.234, so it was reverted.  Same lesson as everything
  else on this part: added area perturbs placement more than it shortens
  the critical path.
- **Baseline cycle correction**: current HEAD measures stream 4,718,719,
  matrix 8,784,894, mixed 426,625, crypto 31,457,521 (total 45,387,759),
  marginally better than the 45,392,629 logged for 7e15c0b.
- **EXT SRAM controller pblock**: the baseline's slowest path is the EXT
  controller's rsp_state -> req_be_n loop (FSM placed at X0-1Y57-94 while
  its control-pin IOB registers sit at X0Y112).  A pblock pulling
  u_CPU/u_LSU/u_EXT/u_RAM to SLICE_X0Y60:SLICE_X15Y125 improved the
  post-place estimate (+0.073 -> +0.090) but degraded routing to
  -0.209, and the failing path moved to the *BSE* controller's
  LSU -> req_be_n (the unconstrained neighbor shifted).  The whole
  design sits at the wall: every placement intervention just moves the
  bottleneck to the next controller.  Reverted.
- **BPU two-entry younger-first (restricted, objective 1.3)**: let the
  skid entry issue while the head is a store whose write data is still in
  flight, gated to a ready non-memory, non-branch younger op (no 6-bit
  prs compare needed: renaming removes WAW/WAR and a store writes no
  register).  Instrumentation shows use_skd fires *zero* times in all
  four workloads: crypto/matrix stores consume near-ALU results and are
  data-ready by the time they reach the BPU head, while stream's blocked
  store is followed by the next LOAD, which the guard excludes.  Allowing
  the younger load would require an address/domain compare on the issue
  path to preserve store->load memory order, which is as expensive as the
  rejected general version.  Conclusion: the LSU-level store buffer is
  the right mechanism for stream; the BPU-level reordering has no
  workload payoff.  Reverted.
- Implement a small ExtRAM write-through cache for matrix C/A reuse.
- Revisit a register-bounded store buffer for stream IPC 1.
- Re-run the official frequency sweep for every candidate and only accept
   WNS >= 0.07 ns for hardware safety.

## SRAM response FIFO + LSU store buffer

Two committed changes after the cache reversion, both functionally clean
and cycle-measured at 179.6 MHz:

1. `RAM.sv`: the single rsp_state holding slot became a two-entry elastic
   response buffer.  `req_end` is now unconditional at the last SRAM cycle
   and reads are gated at issue only when both response slots are occupied
   (the single outstanding read always fits), so the former worst path
   `rsp_state -> req_end -> tmp_state -> req_be_n` is purely
   register-driven.  Cycle-neutral on all workloads.
2. `LSU.sv`: one request slot per memory domain (BSE/EXT/URT).  A store
   with pending write data absorbs the ALU/MUL/LSU writeback inside its own
   slot, so it blocks only its domain: the next load to a different domain
   (stream's BaseRAM read behind an ExtRAM store) issues immediately.  A
   single slot per domain preserves program order with no cross-domain
   compare, and each controller receives its slot's request directly.
   Stream reaches IPC 1.0: 3,932,288 cycles (-16.7%); the other workloads
   are unchanged.

Four-workload total is now 44,601,328 (-1.73% vs the 45,392,629
supervisor baseline).  The first combined build measured WNS -0.341 with
the worst path `sb_data.Rs2.byp -> BSE req_wdata` (the buffered store's
Timing measurements (all functional and cycle-verified first):

| Design | Best WNS @179.6 | Notes |
|---|---|---|
| baseline | +0.073 | 6349a2a |
| + response FIFO | -0.098 | rsp_state path gone, new worst IFU -> EXT req_wdata |
| + store buffer | -0.341 | worst sb_data.byp -> BSE req_wdata |
| store buffer + sb_go + IFU tie-off + rst_done | -0.445/-0.497 | worst rst -> req_be_n, then sb_data.addr -> req_wdata |
| store buffer, 174-180 MHz sweep | -0.308..-0.371 | does not close |
| per-domain slots + response FIFO | -0.591 | worst BPU byp -> MUL DSP CE |
| per-domain slots (no response FIFO) | -0.865 | worst BPU byp -> bse slot capture (3x XIU bus fanout) |

The IPC-1.0 stream machinery (store buffer or per-domain slots) is a real
-1.73% cycle win (44,601,328 total) but every implementation perturbs the
marginal baseline placement by 0.3-0.9 ns, far past the ~0.07 ns budget
that would break even against the lost frequency.  This reproduces the
earlier conclusion on this part: the 179.6 MHz baseline sits so close to
the timing wall that added LSU/issue logic loses more frequency than the
IPC saves.  All SRAM/LSU experiments were reverted to the 6349a2a
baseline; the response FIFO, store buffer, per-domain slots and reset
gate remain recorded in git history.  The remaining levers with enough
headroom are dual issue and a placement-closing cache, both large.

## Restricted dual issue (BPU skid as a second ALU channel)

Implemented objective 4.1 in its minimal form: the BPU's skid entry issues
in the same cycle as the register entry when the register op is a MUL or
memory access and the skid op is a ready, independent ALU op.  One ALU with
an input mux serves both channels, and the WBU keeps a single write port
because a MUL/LSU primary op produces no immediate result.  The frontend,
rename and register file stay single-width, and the in-order issue order
means an issued pair is always older than any flushing branch, so the flush
rollback FSM needs no extra entries.

Functionally correct (fib + all four workloads pass; commit order remains
within the 32-entry difftest window).  Crypto fires 1,048,576 dual issues
(2/iteration) and stream fires none (its loads never stall with an ALU op
behind them).  Cycles are unchanged on every workload: the off-chain ALU
ops were already hidden in the load/mul latency, so issue bandwidth is not
the bottleneck - the RAW memory chain is.  A zero-benefit second channel
is pure area on a placement-fragile part, so the change was reverted.
This confirms the doc's earlier note that only a latency reduction (cache,
shorter MUL) or full out-of-order issue moves crypto, not issue width.

## 256 KiB ExtRAM cache with 3-cycle misses

Revived the simplified cache control (single outstanding load, unified
FIFO, store-direct, INITING walk) at 256 KiB (eight 8K-row sub-caches, 4-bit
tag) and integrated the two-entry response FIFO so a miss fill is captured
into registers one cycle after the response and the next request switches
the pins on the response edge (3-cycle miss, no +1 issue gate).  A store's
first-cycle cache update takes the single write port over a coincident
held fill; the fill waits one extra cycle in its capture registers.

Functional on all workloads.  Crypto hits 257,935 loads = 12% (matching the
earlier 256 KiB measurement), matrix 98%.  Cycles: stream 4,726,797
(+8192 INITING), matrix 8,145,542 (-7.3%), mixed 418,318 (-1.9%), crypto
32,256,237 (+2.5%).  The ~1M-cycle cache machinery overhead on crypto
cancels the 12% hits, so the total is ~+0.3% vs baseline - the break-even
crypto hit rate is ~50%, which only a 1 MiB array reaches, and that array
does not close timing.  Reverted; the cache direction is now measured at
64 KiB (aliases matrix A/C), 256 KiB (cycle loss), 512 KiB (interpolates)
and 1 MiB (timing loss).

## Cycle-neutral timing combination and frequency scan

The three cycle-neutral SRAM-side changes - two-entry response FIFO,
registered rst_done reset gate, and the unused ExtRAM IFU tie-off - were
re-applied together and keep every workload at its exact baseline cycle
count (45,392,629 total).  At 179.6 MHz the official WNS improved from
+0.073 (baseline) to +0.141; the worst path moved from
rsp_state -> req_be_n to the BPU -> ALU -> WBU result chain.

Official frequency scan (one roll each unless noted):

| Freq | WNS |
|---|---|
| 179.6 | +0.141 |
| 180.0 | -0.142 |
| 181.0 | +0.212 |
| 182.0 | -0.020 |
| 183.0 | -0.035 |
| 184.0 | -0.030 |
| 185.0 | +0.017 |
| 185.0 (reroll) | +0.017 |

The scan is strongly non-monotonic: each MMCM frequency reseeds the
placement.  185 MHz closed twice at +0.017 (250.4 ms + 5 ms with the
baseline cycles), and 181 MHz has a comfortable +0.212 (255.8 ms + 5 ms).
185 MHz is the best measured operating point; 181 MHz is the conservative
hardware-safe pick.  Both are improvements over the 179.6 MHz baseline
(257.7 ms + 5 ms).

## Two-stage fused multiply (REVERTED after on-board failure)

The fused two-stage MUL passed every Verilator simulation and three
189.0 MHz builds (WNS +0.057), and reduced crypto to 30,408,946 cycles.
On the real board it hangs: supervisor MATRIX and CRYPTONIGHT both hit
"timeout during WaitDone".  The 7478df9 design measures 248 ms on the
board, so the multiply fusion was reverted to the three-stage MUL.  The
fused partial-product + sum stage is presumably too marginal on silicon
at these frequencies despite the positive static WNS; keep the multiplier
three stages for hardware safety and sweep 186-196 MHz instead.

186.0-196.0 MHz sweep at 0.1 MHz steps (three-stage MUL, 7478df9 design),
WNS taken from the Design Timing Summary table:

Only nine scattered points close, all at or below 189.5 MHz:
186.0 +0.078, 186.1 +0.066, 186.4 +0.002, 186.8 +0.047, 186.9 +0.055,
187.2 +0.074, 188.4 +0.035, 189.2 +0.069, 189.5 +0.019.

Every 190.0-196.0 MHz point violates timing; the closest misses are
192.7 (-0.005), 190.9 (-0.092), 194.5 (-0.094), 195.0 (-0.139),
196.0 (-0.152).  The closing ceiling is therefore ~189.5 MHz
(244 ms + 5 ms, board-confirmed).  240 ms needs >= 193.15 MHz, so it is
not reached by this design; the gap is ~0.1-0.2 ns or ~1.1M cycles.

## Core pblock (RRU + XIU + LSU)

Pinning the rename/issue/execute cluster to SLICE_X0Y55:SLICE_X45Y150
shortens the route-dominated LSU->BPU->ALU->WBU and LSU->SRAM-issue
paths:

| Freq | before | with pblock |
|---|---|---|
| 189.5 | -0.141 | -0.045 |
| 192.7 | -0.225 | -0.197 |
| 194.5 | -0.400 | -0.323 |

A consistent +0.03..+0.10 ns across the three points.  The worst path
after the pblock is the WBU prd -> BPU bypass -> LSU request -> WBU skid
forward chain, still route-dominated.  Kept.

190.0-200.0 MHz sweep at 1.0 MHz steps (with the pblock): no positive WNS.
190.0 is the closest at -0.027; the rest are -0.08..-0.39.  The pblocked
design still does not reach 190 MHz.

## 16-entry word cache (reverted: net loss)

A sixteen-entry direct-mapped write-through cache with index word[3:0]
and tag word[19:4] is functionally correct but loses cycles everywhere:
stream 4,718,720 (+1), matrix 10,554,362 (+20.1%), mixed 451,185 (+5.8%),
crypto 33,554,553 (+6.7%).  The consecutive words of matrix's B/C groups
share the same index, so the hit rate is near zero while the 4-cycle miss
(+1 response gate) taxes every load.  This confirms the fetch-4 sector
structure is required: matrix's B/C accesses are 16-byte-aligned groups of
four consecutive words, so fetching a whole sector on the first miss turns
three of every four loads into hits (~1.3M hits).  The sector fetch must be
gated by a sequential-address detector to avoid fetching three unused words
per crypto load.  Reverted to the baseline EXT wrapper.

## 16 KiB sector cache on EXT (demand fill, kept)

The sixteen-entry cache failed because consecutive words thrashed one
index.  The replacement is a direct-mapped sector cache: one 16-byte line
per entry (four words), index = word[11:2] over 1024 sectors (16 KiB of
BRAM data, one BRAM36 per word plane), tag = word[19:12], and a valid bit
per word so a partially filled sector serves only the words that have
arrived.  The lookup runs in the same cycle as the speculative SRAM read
and the fill policy keeps the miss latency exactly at the baseline RAM
latency:

  - hit  -> answer at T+2 from the planes, the speculative SRAM read is
            cancelled and the port frees one cycle early;
  - miss -> the speculative read completes normally (3 cycles) and the
            response is written into its sector word one cycle later;
  - word stores write through to the SRAM and refresh their line only when
            the sector is already resident (stores never allocate, so a
            store stream cannot evict a hot row);
  - byte accesses bypass the cache and invalidate their word when resident;
  - the fill is dropped, never replayed, when a store or byte access is
            active, so a delayed fill can never shadow a fresher store.

The BRAM valid planes have no synchronous reset, so a reset walks every
line once to clear them; requests flow at baseline speed during the walk
with the cache disabled, so the ~1024-cycle walk adds no latency.

Cycle results at 190 MHz (SIMU):

| workload | baseline | sector cache | delta |
|---|---|---|---|
| stream   | 4,718,719 | 4,718,719 | 0 |
| matrix   | 8,784,894 | 7,946,871 | -9.5% |
| mixed    | 426,625   | 425,831    | -0.19% |
| crypto   | 31,457,521| 31,453,334 | -0.01% |

Matrix re-reads each 96-word B row once per t1 sweep (96 sweeps), so the
16 KiB cache keeps the active B row resident and serves ~838k of the
884,736 B loads from the cache (95% hit rate), exactly the ~838k cycle
saving measured.  Stream's ExtRAM side is write-only, so it is untouched,
and crypto's pseudo-random scratchpad neither regresses nor benefits.

Two implementation bugs were caught by the supervisor tests before this
settled: fills were not gated by the INITING state (a fill at the
INITING->WORKING boundary wrote a stale, unregistered slot), and the cache
index/tag slices on `ing_RAM_addr`/`req_addr` were taken at word-address
bit positions even though `addr_sub_t` keeps byte-address indices [21:2]
(index word[11:2] = byte[13:4], tag word[19:12] = byte[21:14]).  Both
produced wrong answers before being fixed.

### Wider index (IDX_W=12, 64 KiB) does not pay

At IDX_W=12 (4096 sectors) the B row and every C row land on disjoint set
ranges, so hits jump to 1,682,561 (B + nearly all C loads) and fills drop
to 95,338, yet matrix only reaches 8,129,048 cycles, 180k worse than the
1024-sector build.  Once the C loads hit, the SRAM frees ~2/3 of its time
and the loop becomes bound by the single-slot hit queue draining against
the MUL/ADD/store chain in WBU: eight back-to-back hit answers collide with
the multiply results instead of being spaced by the 3-cycle SRAM cadence as
in the miss path.  The cache is no longer the bottleneck; a faster
multiply/ALU/store chain would be needed to exploit the extra hits.  Kept
IDX_W=10 (16 KiB) as the cycle optimum.

### Timing: the valid planes must be BRAM, not distributed RAM

The first 189.5 MHz synthesis of the 16 KiB cache failed with WNS -2.968.
The worst path launched from the tag BRAM output, crossed the store-match
compare and the write-address decode, and ended in the valid planes'
distributed RAM (RAMD64E) data input: 8 logic levels and 4.31 ns of route.
Marking the four valid planes `ram_style = "block"` moves them into BRAM
and removes both the LUTRAM read mux from the hit path and the write
decode from the store path.  The straightforward attribute alone did not
infer BRAM (Vivado rejects two write clauses with different addresses,
init_cnt versus wr_idx), so the valid write port was rewritten with one
muxed address and per-plane enables; synthesis then mapped the planes to
BRAM18s.

With the valid planes in BRAM, the routed WNS at 189.5 MHz improves from
-2.968 to -0.408, and the worst path moves off the cache entirely: it is
the pre-existing LSU WBU head -> RRU merge -> XIU skid chain
(reg_wbu_data[wdata][4] -> skd_WBU_data[wdata][16], 5 logic levels and
4.42 ns of route).  The baseline pblocked design was -0.045 there, so the
cache's presence still perturbs placement by ~0.36 ns.  Expanding the
pblock to SLICE_X0Y50:SLICE_X55Y160 made it worse (-0.651), so the compact
SLICE_X0Y55:SLICE_X45Y150 pblock is kept.  The hit answer was then folded
into the existing response FIFO (removing the hitq_valid ? hitq_data :
SRAM-response mux from the EXT -> LSU -> WBU data path and dropping the
hitq term from the issue-ready gate); this is cycle-neutral in simulation
and left the routed WNS at -0.420, with the critical path moving to the
valid/tag BRAM write-enable driven by the store-match compare.  Pipelining
the store refresh and byte invalidation onto the second SRAM cycle (the
match is captured on the first; req_addr/req_wdata are stable for the whole
three-cycle access) takes that compare off the issue path: phys_opt_design
then reports WNS +0.009/TNS 0, and the routed WNS lands at -0.303.

The remaining 0.26 ns against the cacheless -0.045 is placement noise on
the pre-existing LSU WBU head -> RRU merge -> XIU skid chain (the netlist
change re-places that route-dominated path).  At the 189.5 MHz ceiling this
still costs more than the 838k-cycle matrix gain saves
(44,554,629 cycles / 189.5 MHz = 240 ms; the timing-constrained ~179 MHz
would be ~249 ms), so the next step is placement closure (LOC the cache
BRAMs beside the EXT slice logic, or pin the WBU chain) before a board run.

### A 1 MiB cache does not close timing

xc7a200t has 365 RAMB36 blocks (13.1 Mbit), so a 1 MiB sector cache fits:
~228 RAMB36 of data plus ~12 of tag/valid (66% of the device).  In
simulation it is a real crypto win: the Sim model's 4 MiB RAM makes the
crypto scratchpad 512 K words instead of the board's 256 K, so IDX_W=17
(2 MiB, full coverage of the simulated working set) stands in for the
board's IDX_W=16: crypto 31,457,521 -> 29,392,410 (-2.07M, -6.6%), which
with matrix 8,133,192 / stream 4,718,719 / mixed 420,075 totals
~42.66M cycles = ~230.2 ms at 189.5 MHz.  However the 64K-deep BRAM
arrays (64 cascaded RAMB36 per word plane) explode the placement: the
189.5 MHz phys_opt run reports WNS -1.877 / TNS -3589.  The 1 MiB cache is
infeasible on this part; the 16 KiB sector cache remains the best
configuration.

The routed worst path of the 16 KiB build is not the cache itself but the
pre-existing IFU fetch request -> BSE req_be_n IOB register chain
(ICU_state_reg -> req_oplsu -> req_src -> be_n decode, 45 rows of route,
3.6 ns), displaced by the cache's netlist change.  IFU was added to the
core pblock and the region enlarged in an attempt to re-stabilize it.
Adding IFU and enlarging the pblock made it worse (-0.387), so the compact
RRU/XIU/LSU pblock is kept.

## Word-granularity cache (kept)

Replacing the four-word sector line with a single 32-bit word line removes
the partial fill, the per-word valid planes and the write-allocate question
entirely: a fill writes a whole line, a word store overwrites its own line
and byte accesses invalidate their line, with no tag-match policy.  At 1024
words (4 KiB, one RAMB36 data + one tag + one valid plane) the matrix B-row
still stays resident (87.5% of B loads hit):

| workload | baseline | word cache |
|---|---|---|
| stream   | 4,718,719 | 4,718,719 |
| matrix   | 8,784,894 | 8,019,954 (-8.7%) |
| mixed    | 426,625   | 426,188 |
| crypto   | 31,457,521| 31,453,553 |

The routed WNS at 189.5 MHz is -0.279 (slightly better than the sector
cache's -0.302), with the worst path again a pre-existing reset -> BSE
req_wdata chain, not the cache.

## Raw load-response -> store rs2 bypass (kept)

The LSU store-rs2 latch waited for the load result to reach the WBU head
register, one cycle after the raw SRAM response.  Matching the raw
BSE/EXT/URT responses directly (with fallback to the head register) lets a
store latch its rs2 one cycle earlier.  Stream's ld -> st chain shrinks by
exactly one cycle per iteration:

  stream 4,718,719 -> 3,932,288 (-16.7%, -786k cycles).

matrix/mixed/crypto are unchanged.  Total across the four workloads is now
43,831,983 cycles (~236 ms at 189.5 MHz).

## Raw load-response -> RRU consumer bypass (reverted)

Exposing the same raw response bus to RRU and matching it ahead of the LSU
head register in the BPU Fu bypass takes one cycle off crypto's serial
chain (load -> mul -> add -> store): crypto 31,453,553 -> 30,404,978
(-3.3%), mixed 426,188 -> 422,093, total 42,779,313 (~230.8 ms).  But the
prd compare and mux land on the BPU operand bypass, the pre-existing
critical chain: phys_opt WNS falls from -0.27 to -1.705.  The 1.05M-cycle
gain cannot pay for ~1.4 ns, so it is reverted; the LSU-side store-rs2
latch (stream) stays because it sits off that path.

Removing `iob = "true"` from the RAM request registers was also tried to
kill the recurring logic -> IOB long routes: the pre-route WNS becomes
+0.030, but routing still lands at -0.333, now on the RRU BPU -> ALU ->
XIU WBU-skid chain (five mux LUTs scattered across the pblock, 4.6 ns of
route).  No better than the -0.279 with the IOB registers, and it changes
the board SRAM pin timing, so it is reverted as well.

Tightening the core pblock to SLICE_X0Y55:SLICE_X35Y115 also fails
(-0.560, congestion), so the SLICE_X0Y55:SLICE_X45Y150 pblock stays.  The
remaining worst path is the issue-valid chain: the BPU slot's operand byp
bit -> operand-ready -> issue -> ALU/link result buffer capture -> the
skid data mux select (reg_BPU_IXU[Rs1][byp] -> skd_WBU_data[wdata][25],
five logic levels, ~4.6 ns of scattered route).  All placement knobs
(pblock sizes, IFU inclusion, IOB registers) have been swept; this chain
is the structural timing limit at ~180 MHz static.

## Combinational hit abort (reverted)

Freeing the SRAM port one cycle earlier on a hit (req_end uses the
combinational hit instead of the registered abort) lets back-to-back cache
hits issue at a 1-cycle cadence and cuts matrix 8,019,954 -> 7,447,110.
It also lets the hit answers arrive at 1/cycle, which loses one load
writeback in the dense-hit response flow: the t8=1 multiply reads a stale
B-row-0 value from the PRF (matrix C[128] diverges from the reference at
the second sweep).  The two-slot hit capture was rewritten, but the loss
is downstream of the cache FIFO (LSU/RRU response chain under the higher
answer rate), so the change is reverted until that backpressure is
understood.

## Issue-valid chain restructure (kept)

The BPU operand-ready -> issue chain used to fan out into the per-bit
capture muxes of the XIU WBU skid, the MUL s0 register and the LSU request
register.  Those data registers now latch whenever their slot is open (an
early, register-derived condition); the late issue signal only gates the
one-bit valid flags.  The ALU result therefore no longer waits on the
issue decision before reaching the WBU capture register.  All four
workloads keep their exact cycle counts; 189.5 MHz post-route WNS moves
from -0.279 to -0.246.  Redundant `!rst` terms were also dropped from the
IFU request gates and the EXT SRAM ingress gates: every one is already
reset-safe through its state machine or the reset LSU request register,
so the high-fanout reset leaves those pin-register cones.

## Combinational hit abort, revisited (closed)

The earlier -573k matrix "win" was re-examined commit-by-commit against
the clean design.  The corruption was tracked to the registered abort in
the EXT SRAM work state: with a combinational hit in req_end, the port is
freed one cycle earlier and the next request is already on the pins when
abort_q fires, so the stale abort deasserts the next request's first SRAM
cycle (its response reads back 0).  Fixing that (plus dropping held hits
from the hold queue and a three-slot answer FIFO for hit+miss arrivals in
the same cycle) makes matrix pass, but the cycle total returns to the
8,019,954 baseline: the original 7,447,110 was an artifact of the broken
reads, not of faster hits.  The answer channel, not the SRAM port, paces
matrix's hits, so the combinational abort direction is closed.

## MUL-only raw load-response bypass (pending timing)

Exposing the raw (pre-head-register) LSU response to the XIU and matching
it only for MUL consumers puts the load->mul edge of crypto's serial chain
one cycle earlier without touching the ALU data path: the raw word lands
directly in the MUL input register instead of crossing the adder into the
WBU capture register.  crypto 31,453,553 -> 30,404,978 (-1.05M, -3.3%);
stream/matrix/mixed unchanged.  Total 42,783,408 cycles, ~225.8 ms of
compute at 189.5 MHz (~230.8 ms with the 5 ms board overhead).  The full
RRU-side raw bypass measured WNS -2.3..-2.4 because ALU consumers pulled
the late response through the adder; the XIU-side MUL-only version leaves
the ALU path untouched (WNS -0.203 at 189.5 MHz, limited by the BSE
req_state -> be_n pin path).  A 185.5-193 MHz sweep is in progress to find
the highest closing point: 191 MHz is the 230 ms break-even.

The sweep came back all-negative: 185.5 -0.258, 186.5 -0.564, 187.5 -0.438,
188.5 -0.436, 190.0 -0.488, 190.5 -0.346, 191.0 -0.378, 191.5 -0.461,
191.8 -0.415, 191.9 -0.446, 192.0 -0.139 (reproducible across two builds),
192.1 -0.383, 192.2 -0.435, 192.3 -0.466, 192.4 -0.652, 192.5 -0.487,
193.0 -0.384.  The best point is 192.0 MHz at -0.139 ns; its worst path is
EXT rsp_valid -> LSU request-valid: the answer-FIFO fullness gate ->
controller ready -> request accept -> LSU ready -> issue -> request valid,
six levels of handshake logic.  No point >= 190.15 MHz (the 225 ms compute
break-even for 42,783,408 cycles) closes, so the 230 ms goal is ~0.14 ns
short at the best operating point.

Two further structural variants were tried and reverted: an ExtRAM-only raw
bus (skipping the LSU priority mux) and a per-FU issue split that keeps the
raw compare entirely off the ALU/LSU issue chains.  Both change the
placement so a different one of the ~five equally-tight paths (SRAM pin CE,
ALU adder carry, issue handshake) becomes the worst; 192.0 MHz measured
-0.378/-0.380 and 189.5 MHz -0.389 against -0.139/-0.203 for the merged
bus.  A 193.5-200.5 MHz sweep is all-negative as well (-0.40..-0.75).
Across ~30 builds the design sits ~0.14-0.4 ns over the wall with no
closing point anywhere in 185.5-200.5 MHz.  The remaining levers are the
two-stage multiply (crypto -1.05M, WNS +0.057 historically, but the earlier
board build hung in MATRIX/CRYPTONIGHT) and heroic timing work on the
answer-handshake chain; both need a decision before proceeding.

## Multiplier s2 elimination (rejected)

Presenting the 14-bit partial-product sum combinationally (removing the
local s2 register so the RRU WBU capture register is the last stage) cuts
crypto another -1.05M (29,356,403, total 41,734,833, 230.0 ms at 185.5
MHz).  But the sum then sits on the MUL operand bypass path: 185.7-189.2
MHz sweep measured WNS -1.43..-1.92 with the worst path
MUL_WBU_data -> 2 CARRY4 -> RRU bypass mux -> ALU -> skd_WBU_data.  The
~1.3 ns loss costs more frequency than the cycles earn, so the s2 register
stays.  Same lesson as the raw response: combinational arithmetic must
never land on the operand-bypass data path.

## Parallel head/live raw match (rejected)

Exposing the ExtRAM answer FIFO head and the live SRAM response separately
(registered prds and pre-shifted data) and matching both in parallel in
the XIU removes the prd-select mux chain, but 192.0/189.5 MHz re-measured
-0.331/-0.377 against -0.139/-0.203 for the merged bus.  The prd mux was
never the binding constraint; removing it just reveals the next of the
~five equally-tight paths.  The wall is structural: every path family
(SRAM pin handshake, issue chain, store-bypass-to-pin, ALU adder carry,
raw match) needs ~0.15-0.3 ns, and no single edit moves all of them.

## Remaining-lever audit (closed with evidence)

- Two-cycle multiply: the s0 register is the timing structure that plays
  the DSP AREG role.  Removing it (DSP AREG=0/MREG=1) requires the
  combinational operands ~1.2 ns into the cycle, but the BPU bypass muxes
  and the raw load data arrive ~2.5-4 ns; keeping AREG=1 makes the
  multiply two registered stages plus the capture and the sum, i.e. the
  current three stages.  The earlier board hang (b204b92) and wrong low-32
  (c8b5e02) are both this same wall, not repairable logic.
- Two-cycle SRAM (RAM_CYC=2): the IS61WV102416 tAA is 10 ns and the FPGA
  address output delay ~2.5 ns, so the data cannot be sampled before ~12.5
  ns; 2 cycles is 10.5 ns even at 190 MHz.  The 3-cycle access (15.8 ns)
  is the floor, so the SRAM-side cycles are already minimal.
