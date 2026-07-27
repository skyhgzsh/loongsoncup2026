// test.h -- test configuration
#ifndef EMU_TEST_H
#define EMU_TEST_H
#include "cpu.h"
#include <stddef.h>
#include <stdint.h>

// -- sizes and paths ---------------------------------------
extern char bin_path[256];
extern char uart_path[256];
extern char check_path[256];

// -- test parameters ---------------------------------------
void parse_test(const char *path, Mem *mem, Check *check);
#endif
