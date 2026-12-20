#if defined(__APPLE__)

#include "include/allocation_count.h"
#include <pthread.h>
#include <stdint.h>

// Darwin's allocator calls `malloc_logger` for every allocation and deallocation of every zone.
// It is declared in no public header; its shape is the one in libmalloc's stack_logging.h.
typedef void(malloc_logger_t)(uint32_t type, uintptr_t arg1, uintptr_t arg2, uintptr_t arg3,
                              uintptr_t result, uint32_t num_hot_frames_to_skip);
extern malloc_logger_t *malloc_logger;

// The type bits of stack_logging.h: 2 is an allocation, 4 a deallocation; a realloc carries both.
enum {
    allocation_count_type_allocate = 2,
    allocation_count_type_deallocate = 4,
};

// The process-wide count: every thread adds to it, so work on a worker thread is in it.
static uint64_t allocation_count_calls = 0;
static uint64_t allocation_count_bytes = 0;

static pthread_once_t allocation_count_once = PTHREAD_ONCE_INIT;
static malloc_logger_t *allocation_count_previous;

// Runs inside the allocator: it must not allocate. Only atomic additions happen here.
// The size is arg2 for malloc, calloc, valloc and memalign; a realloc gives the old block in arg2 and the size in arg3.
static void allocation_count_logger(uint32_t type, uintptr_t arg1, uintptr_t arg2, uintptr_t arg3,
                                    uintptr_t result, uint32_t skip) {
    if (type & allocation_count_type_allocate) {
        uintptr_t size = (type & allocation_count_type_deallocate) ? arg3 : arg2;
        __atomic_fetch_add(&allocation_count_calls, 1, __ATOMIC_RELAXED);
        __atomic_fetch_add(&allocation_count_bytes, (uint64_t)size, __ATOMIC_RELAXED);
    }
    if (allocation_count_previous != NULL) {
        allocation_count_previous(type, arg1, arg2, arg3, result, skip + 1);
    }
}

static void allocation_count_install(void) {
    allocation_count_previous = malloc_logger;
    malloc_logger = allocation_count_logger;
}

darwin_allocation_count darwin_allocation_count_read(void) {
    pthread_once(&allocation_count_once, allocation_count_install);
    darwin_allocation_count count;
    count.calls = __atomic_load_n(&allocation_count_calls, __ATOMIC_RELAXED);
    count.bytes = __atomic_load_n(&allocation_count_bytes, __ATOMIC_RELAXED);
    return count;
}

#endif
