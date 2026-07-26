// cpu.h -- CPU state and instruction commit trace
#ifndef EMU_CPU_H
#define EMU_CPU_H
#include <stddef.h>
#include <stdint.h>

#define BIN_SZ (8 * 1024 * 1024)
#define UART_SZ 256

// -- CPU stage ----------------------------------------------
enum { INIT, RUN, TIMEOUT, FINISH };

// -- instruction commit trace ------------------------------
typedef struct {
  // basic
  uint32_t cntr;
  uint32_t pc;
  uint32_t inst;
  // class
  uint32_t is_alu;
  uint32_t is_mul;
  uint32_t is_bj;
  uint32_t is_load;
  uint32_t is_store;
  // exec
  uint32_t npc;
  uint32_t addr;
  uint32_t strb;
  uint32_t wen;
  uint32_t sign;
  uint32_t data;
  uint32_t rd;
} Commit;

// -- CPU state ---------------------------------------------
typedef struct {
  _Alignas(4096) uint8_t mem[BIN_SZ];
  _Alignas(4096) uint8_t check_buf[BIN_SZ];
  uint8_t uart_in[UART_SZ];
  size_t uart_index;
  size_t uart_len;
  size_t check_len;
  uint32_t check_addr;
  int tx_on;
  int stage;
  int perf_en;
  uint32_t max_cycles;
  uint32_t cntr;
  uint32_t perf;
  // performance counters by instruction class
  uint32_t perf_alu;
  uint32_t perf_mul;
  uint32_t perf_bj;
  uint32_t perf_load;
  uint32_t perf_store;
  uint32_t pc;
  uint32_t gr[32];
} CPU;

extern CPU cpu;

Commit cpu_commit(const CPU *cpu);
void cpu_apply(CPU *cpu, const Commit *c);
void main_loop(CPU *cpu);
void check_mem(const CPU *cpu);
#endif
