// main.c -- LA32R emulator entry point
#include "mem.h"
#include "test.h"
#include <stdio.h>

int main(int argc, char **argv) {
  if (argc < 2) {
    fprintf(stderr, "Usage: %s <test.test>\n", argv[0]);
    return 1;
  }

  parse_test(argv[1], &cpu);
  cpu.pc = SRAM_BASE;
  cpu.stage = RUN;

  printf("[emu] bin        = %s\n", bin_path);
  printf("[emu] uart_in    = %s (%zu bytes)\n",
         cpu.uart_len ? uart_path : "(none)", cpu.uart_len);
  printf("[emu] max_cycles = %u\n", cpu.max_cycles);
  printf("[emu] check_bin  = %s (%zu bytes)\n",
         cpu.check_len ? check_path : "(none)", cpu.check_len);
  printf("[emu] check_addr = 0x%08X\n", cpu.check_addr);

  main_loop(&cpu);

  printf("[emu] stage  = %d\n", cpu.stage);
  printf("[emu] cntr   = %u\n", cpu.cntr);
  printf("[emu] perf   = %u\n", cpu.perf);

  printf("[emu] perf_alu   = %u\n", cpu.perf_alu);
  printf("[emu] perf_mul   = %u\n", cpu.perf_mul);
  printf("[emu] perf_bj    = %u\n", cpu.perf_bj);
  printf("[emu] perf_load  = %u\n", cpu.perf_load);
  printf("[emu] perf_store = %u\n", cpu.perf_store);
  check_mem(&cpu);
  return 0;
}
