// cpu.h -- CPU state and instruction commit trace
#ifndef EMU_CPU_H
#define EMU_CPU_H
#include <stddef.h>
#include <stdio.h>
#include <stdint.h>

#define BIN_SZ (8 * 1024 * 1024)
#define UART_SZ 256

// -- CPU stage ----------------------------------------------
typedef enum { INIT, RUN, TIMEOUT, FINISH } stage_t;

// -- memory subsystem (SRAM + UART) -------------------------
typedef struct {
  _Alignas(4096) uint8_t mem[BIN_SZ];
  uint8_t uart_in[UART_SZ];
  size_t uart_index;
  size_t uart_len;
  int tx_on;
} Mem;

// -- instruction classification (per-step) ------------------
typedef struct {
  uint32_t is_alu;
  uint32_t is_mul;
  uint32_t is_bj;
  uint32_t is_load;
  uint32_t is_store;
} Class;

// -- performance counters (accumulated) ---------------------
typedef struct {
  int perf_en;
  uint32_t perf;
  uint32_t perf_alu;
  uint32_t perf_mul;
  uint32_t perf_bj;
  uint32_t perf_load;
  uint32_t perf_store;
} Perf;

// -- test check state ---------------------------------------
typedef struct {
  _Alignas(4096) uint8_t check_buf[BIN_SZ];
  size_t check_len;
  uint32_t check_addr;
  stage_t stage;
  uint32_t max_cycles;
} Check;

// -- CPU architectural state --------------------------------
typedef struct {
  uint32_t PC;
  uint32_t gr[32];
  uint32_t cntr;
} Core;

// -- instruction commit trace -------------------------------
typedef struct {
  uint32_t cntr;
  uint32_t PC;
  uint32_t inst;
  uint32_t NPC;
  uint32_t addr;
  uint32_t strb;  // access length: 1=byte, 2=halfword, 4=word
  uint32_t wen;
  uint32_t sign;
  uint32_t data;
  uint32_t rd;
} Commit;

// -- combined step result -----------------------------------
typedef struct {
  Commit commit;
  Class cls;
} Step;

// -- API ----------------------------------------------------
Step cpu_step(const Core *core, const Mem *mem);
void cpu_apply(Core *core, Mem *mem, Perf *perf, Check *check, const Step *s);
void cpu_perf(Perf *perf, const Class *cls);
void main_loop(Core *core, Mem *mem, Perf *perf, Check *check,
               FILE *commit_trace);
void check_mem(const Mem *mem, const Check *check);
#endif
