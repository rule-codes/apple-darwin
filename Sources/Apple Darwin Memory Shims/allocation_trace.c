#if defined(__APPLE__)

#include "include/allocation_count.h"
#include "include/allocation_trace.h"
#include <dlfcn.h>
#include <execinfo.h>
#include <pthread.h>
#include <sched.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>

// Why this part is C: it runs inside the allocator, where it must not allocate.

// `own_frames` is room for the frames of the logger and the allocator, which a call's addresses leave out.
enum { slot_count = 16, depth_limit = 128, own_frames = 8 };

struct darwin_allocation_trace {
    size_t depth;
    size_t capacity;
    size_t next;
    size_t mapped;
    // `capacity` records follow, each of `depth + own_frames + 2` words: the size, the length, the addresses.
    uintptr_t records[];
};

int darwin_allocation_trace_active = 0;
static darwin_allocation_trace* slots[slot_count];
static int writers = 0;
// A key and not `__thread`: a thread's first use of a `__thread` variable may allocate.
static pthread_key_t paused_key;
static pthread_once_t paused_once = PTHREAD_ONCE_INIT;

static void create_paused_key(void) {
    pthread_key_create(&paused_key, NULL);
}

int darwin_allocation_trace_pause(int paused) {
    pthread_once(&paused_once, create_paused_key);
    int before = pthread_getspecific(paused_key) != NULL;
    pthread_setspecific(paused_key, paused ? (void*)1 : NULL);
    return before;
}

static size_t stride_of(size_t depth) {
    return depth + own_frames + 2;
}

void darwin_allocation_trace_add(size_t size) {
    if (pthread_getspecific(paused_key) != NULL) return;
    __atomic_fetch_add(&writers, 1, __ATOMIC_SEQ_CST);
    // `backtrace` follows frame pointers and allocates nothing.
    void* frames[depth_limit + own_frames];
    int walked = backtrace(frames, depth_limit + own_frames);
    for (size_t slot = 0; slot < slot_count; slot++) {
        darwin_allocation_trace* trace = __atomic_load_n(&slots[slot], __ATOMIC_SEQ_CST);
        if (trace == NULL) continue;
        size_t index = __atomic_fetch_add(&trace->next, 1, __ATOMIC_RELAXED);
        if (index >= trace->capacity) continue;
        uintptr_t* record = trace->records + index * stride_of(trace->depth);
        size_t length = walked > 0 ? (size_t)walked : 0;
        if (length > trace->depth + own_frames) length = trace->depth + own_frames;
        record[0] = size;
        record[1] = length;
        memcpy(record + 2, frames, length * sizeof(void*));
    }
    __atomic_fetch_sub(&writers, 1, __ATOMIC_SEQ_CST);
}

darwin_allocation_trace* darwin_allocation_trace_start(size_t depth, size_t capacity) {
    if (depth > depth_limit) depth = depth_limit;
    size_t words;
    size_t bytes;
    if (__builtin_mul_overflow(capacity, stride_of(depth), &words)
        || __builtin_mul_overflow(words, sizeof(uintptr_t), &bytes)
        || __builtin_add_overflow(bytes, sizeof(darwin_allocation_trace), &bytes)) {
        return NULL;
    }
    pthread_once(&paused_once, create_paused_key);
    // Installs the logger.
    darwin_allocation_count_process();
    // Mapped, not allocated, so that a recording is in no allocation count.
    void* memory = mmap(NULL, bytes, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANON, -1, 0);
    if (memory == MAP_FAILED) return NULL;
    darwin_allocation_trace* trace = memory;
    trace->depth = depth;
    trace->capacity = capacity;
    trace->next = 0;
    trace->mapped = bytes;
    for (size_t slot = 0; slot < slot_count; slot++) {
        darwin_allocation_trace* empty = NULL;
        if (__atomic_compare_exchange_n(&slots[slot], &empty, trace, 0, __ATOMIC_SEQ_CST, __ATOMIC_SEQ_CST)) {
            __atomic_fetch_add(&darwin_allocation_trace_active, 1, __ATOMIC_SEQ_CST);
            return trace;
        }
    }
    munmap(memory, bytes);
    return NULL;
}

void darwin_allocation_trace_stop(darwin_allocation_trace* trace) {
    for (size_t slot = 0; slot < slot_count; slot++) {
        darwin_allocation_trace* expected = trace;
        if (__atomic_compare_exchange_n(&slots[slot], &expected, NULL, 0, __ATOMIC_SEQ_CST, __ATOMIC_SEQ_CST)) {
            __atomic_fetch_sub(&darwin_allocation_trace_active, 1, __ATOMIC_SEQ_CST);
            break;
        }
    }
    while (__atomic_load_n(&writers, __ATOMIC_SEQ_CST) != 0) sched_yield();
}

size_t darwin_allocation_trace_count(const darwin_allocation_trace* trace) {
    return trace->next < trace->capacity ? trace->next : trace->capacity;
}

size_t darwin_allocation_trace_lost(const darwin_allocation_trace* trace) {
    return trace->next - darwin_allocation_trace_count(trace);
}

// The logger's frames and libmalloc's, known by where they are.
static int of_the_allocator(uintptr_t address) {
    Dl_info info;
    if (dladdr((void*)(address - 1), &info) == 0) return 0;
    if (info.dli_fname != NULL && strstr(info.dli_fname, "libsystem_malloc") != NULL) return 1;
    return info.dli_sname != NULL
        && (strcmp(info.dli_sname, "darwin_allocation_trace_add") == 0
            || strcmp(info.dli_sname, "allocation_count_logger") == 0);
}

const uintptr_t* darwin_allocation_trace_call(const darwin_allocation_trace* trace, size_t index, size_t* length,
                                              size_t* size) {
    const uintptr_t* record = trace->records + index * stride_of(trace->depth);
    size_t first = 0;
    while (first < record[1] && of_the_allocator(record[2 + first])) first++;
    size_t kept = record[1] - first;
    *size = record[0];
    *length = kept < trace->depth ? kept : trace->depth;
    return record + 2 + first;
}

void darwin_allocation_trace_free(darwin_allocation_trace* trace) {
    munmap(trace, trace->mapped);
}

int darwin_allocation_trace_locate(uintptr_t address, const char** module, uintptr_t* base, const char** symbol,
                                   uintptr_t* symbol_address) {
    Dl_info info;
    if (dladdr((void*)(address - 1), &info) == 0 || info.dli_fname == NULL) return 0;
    *module = info.dli_fname;
    *base = (uintptr_t)info.dli_fbase;
    *symbol = info.dli_sname;
    *symbol_address = (uintptr_t)info.dli_saddr;
    return 1;
}

#endif
