#ifndef DARWIN_ALLOCATION_COUNT_H
#define DARWIN_ALLOCATION_COUNT_H

#if defined(__APPLE__)

#include <stdint.h>

/// Every allocation call of the whole process since counting started, and the bytes they asked for.
typedef struct {
    uint64_t calls;
    uint64_t bytes;
} darwin_allocation_count;

/// Starts counting on its first call, then reads the count of the whole process: every thread is in it.
darwin_allocation_count darwin_allocation_count_read(void);

#endif

#endif
