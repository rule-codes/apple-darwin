#ifndef DARWIN_ALLOCATION_COUNT_H
#define DARWIN_ALLOCATION_COUNT_H

#if defined(__APPLE__)

/// Starts counting the allocation calls of the calling thread. Idempotent.
void darwin_allocation_count_start(void);

/// The allocation calls the calling thread made since it started counting, or 0 when it never did.
long darwin_allocation_count_read(void);

#endif

#endif
