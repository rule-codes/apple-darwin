#ifndef DARWIN_ALLOCATION_COUNT_H
#define DARWIN_ALLOCATION_COUNT_H

#if defined(__APPLE__)

#include <stdint.h>

/// Allocation calls, and the bytes they asked for.
typedef struct {
    uint64_t calls;
    uint64_t bytes;
} darwin_allocation_count;

/// The count of the whole process since counting started, which the first call does: every thread is in it.
darwin_allocation_count darwin_allocation_count_process(void);

/// The count of the calling thread alone, since its first call of this function.
darwin_allocation_count darwin_allocation_count_thread(void);

#endif

#endif
