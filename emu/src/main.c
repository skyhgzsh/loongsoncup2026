// main.c -- LA32R emulator entry point
#include "mem.h"
#include "test.h"
#include <stdio.h>

// Stored in BSS to avoid 8 MiB stack allocation
static Mem mem;
static Check check;

int main(int argc, char **argv) {
  if (argc < 2) {
    fprintf(stderr, "Usage: %s <test.test>\n", argv[0]);
    return 1;
  }

  parse_test(argv[1], &mem, &check);

  Core core = {.PC = SRAM_BASE};
  Perf perf = {0};
  check.stage = RUN;

  printf("[emu] bin        = %s\n", bin_path);
  printf("[emu] uart_in    = %s (%zu bytes)\n",
         mem.uart_len ? uart_path : "(none)", mem.uart_len);
  printf("[emu] max_cycles = %u\n", check.max_cycles);
  printf("[emu] check_bin  = %s (%zu bytes)\n",
         check.check_len ? check_path : "(none)", check.check_len);
  printf("[emu] check_addr = 0x%08X\n", check.check_addr);

  main_loop(&core, &mem, &perf, &check);

  printf("[emu] stage  = %d\n", check.stage);
  printf("[emu] cntr   = %u\n", core.cntr);
  printf("[emu] perf   = %u\n", perf.perf);
  printf("[emu] perf_alu   = %u\n", perf.perf_alu);
  printf("[emu] perf_mul   = %u\n", perf.perf_mul);
  printf("[emu] perf_bj    = %u\n", perf.perf_bj);
  printf("[emu] perf_load  = %u\n", perf.perf_load);
  printf("[emu] perf_store = %u\n", perf.perf_store);

  check_mem(&mem, &check);
  return 0;
}
