#if defined(__APPLE__)

#include "include/allocation_count.h"
#include <pthread.h>
#include <stdint.h>
#include <stdlib.h>

// Darwin's allocator calls `malloc_logger` for every allocation and deallocation of every zone.
// It is declared in no public header; its shape is the one in libmalloc's stack_logging.h.
typedef void(malloc_logger_t)(uint32_t type, uintptr_t arg1, uintptr_t arg2, uintptr_t arg3,
                              uintptr_t result, uint32_t num_hot_frames_to_skip);
extern malloc_logger_t *malloc_logger;

// The type bits of stack_logging.h: 2 is an allocation, 4 a deallocation; a realloc carries both.
enum { allocation_count_type_allocate = 2 };

static pthread_key_t allocation_count_key;
static pthread_once_t allocation_count_once = PTHREAD_ONCE_INIT;
static malloc_logger_t *allocation_count_previous;

// Runs inside the allocator: it must not allocate. `pthread_getspecific` reads a slot of the thread and does not.
static void allocation_count_logger(uint32_t type, uintptr_t arg1, uintptr_t arg2, uintptr_t arg3,
                                    uintptr_t result, uint32_t skip) {
    if (type & allocation_count_type_allocate) {
        long *count = pthread_getspecific(allocation_count_key);
        if (count != NULL) *count += 1;
    }
    if (allocation_count_previous != NULL) {
        allocation_count_previous(type, arg1, arg2, arg3, result, skip + 1);
    }
}

static void allocation_count_install(void) {
    pthread_key_create(&allocation_count_key, free);
    allocation_count_previous = malloc_logger;
    malloc_logger = allocation_count_logger;
}

void darwin_allocation_count_start(void) {
    pthread_once(&allocation_count_once, allocation_count_install);
    if (pthread_getspecific(allocation_count_key) != NULL) return;
    // Allocated before the slot is set, so this allocation is not counted.
    long *count = calloc(1, sizeof(long));
    if (count != NULL) pthread_setspecific(allocation_count_key, count);
}

long darwin_allocation_count_read(void) {
    pthread_once(&allocation_count_once, allocation_count_install);
    long *count = pthread_getspecific(allocation_count_key);
    return count == NULL ? 0 : *count;
}

#endif
