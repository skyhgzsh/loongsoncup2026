// test.c -- test configuration loader
#include "test.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

char bin_path[256];
char uart_path[256];
char check_path[256];
static size_t read_file(const char *path, uint8_t *buf, size_t max) {
  if (!path || !path[0])
    return 0;
  FILE *f = fopen(path, "rb");
  if (!f) {
    fprintf(stderr, "cannot open %s\n", path);
    exit(1);
  }
  fseek(f, 0, SEEK_END);
  long len = ftell(f);
  if (len > (long)max) {
    fprintf(stderr, "%s too large\n", path);
    exit(1);
  }
  fseek(f, 0, SEEK_SET);
  if (fread(buf, 1, (size_t)len, f) != (size_t)len) {
    fprintf(stderr, "read error %s\n", path);
    exit(1);
  }
  fclose(f);
  return (size_t)len;
}

void parse_test(const char *path, Mem *mem, Check *check) {
  FILE *f = fopen(path, "r");
  if (!f) {
    fprintf(stderr, "cannot open %s\n", path);
    exit(1);
  }
  char line[256];
  while (fgets(line, sizeof(line), f)) {
    char key[64] = "", val[256] = "";
    sscanf(line, " %63[^= ] = %255[^\r\n]", key, val);
    if (!strcmp(key, "bin") && val[0]) {
      snprintf(bin_path, sizeof(bin_path), "%s", val);
      read_file(val, mem->mem, BIN_SZ);
    } else if (!strcmp(key, "uart_in") && val[0]) {
      snprintf(uart_path, sizeof(uart_path), "%s", val);
      mem->uart_len = read_file(val, mem->uart_in, UART_SZ);
    } else if (!strcmp(key, "check_bin") && val[0]) {
      snprintf(check_path, sizeof(check_path), "%s", val);
      check->check_len = read_file(val, check->check_buf, BIN_SZ);
    } else if (!strcmp(key, "max_cycles"))
      check->max_cycles = (uint32_t)strtoul(val, NULL, 0);
    else if (!strcmp(key, "check_addr"))
      check->check_addr = (uint32_t)strtoul(val, NULL, 0);
  }
  fclose(f);
}
