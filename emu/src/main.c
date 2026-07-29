// main.c -- LA32R emulator entry point
#include "mem.h"
#include "test.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// Stored in BSS to avoid 8 MiB stack allocation
static Mem mem;
static Check check;

int main(int argc, char **argv) {
  FILE *commit_trace = NULL;
  uint32_t max_cycles_override = 0;
  for (int arg = 2; arg < argc; arg++) {
    if (!strcmp(argv[arg], "--commit-trace") && arg + 1 < argc) {
      commit_trace = fopen(argv[++arg], "w");
      if (!commit_trace) {
        perror(argv[arg]);
        return 1;
      }
    } else if (!strcmp(argv[arg], "--max-cycles") && arg + 1 < argc) {
      max_cycles_override = (uint32_t)strtoul(argv[++arg], NULL, 0);
    } else {
      fprintf(stderr, "Usage: %s <test.test> [--max-cycles N] "
                      "[--commit-trace PATH]\n", argv[0]);
      return 1;
    }
  }

  if (argc < 2) {
    fprintf(stderr, "Usage: %s <test.test> [--max-cycles N] "
                    "[--commit-trace PATH]\n", argv[0]);
    return 1;
  }

  parse_test(argv[1], &mem, &check);
  if (max_cycles_override) check.max_cycles = max_cycles_override;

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

  main_loop(&core, &mem, &perf, &check, commit_trace);
  if (commit_trace) fclose(commit_trace);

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
