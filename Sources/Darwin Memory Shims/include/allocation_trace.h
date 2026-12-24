#ifndef DARWIN_ALLOCATION_TRACE_H
#define DARWIN_ALLOCATION_TRACE_H

#if defined(__APPLE__)

#include <stddef.h>
#include <stdint.h>

/// One recording of the allocation calls of the whole process, in memory that is mapped before it starts.
typedef struct darwin_allocation_trace darwin_allocation_trace;

/// Starts a recording that keeps up to `capacity` calls, each with up to `depth` return addresses (at most 128).
/// Null when the memory cannot be mapped or 16 recordings already run.
darwin_allocation_trace* _Nullable darwin_allocation_trace_start(size_t depth, size_t capacity);

/// Ends the recording. No thread writes to it after this returns.
void darwin_allocation_trace_stop(darwin_allocation_trace* _Nonnull trace);

/// The calls kept.
size_t darwin_allocation_trace_count(const darwin_allocation_trace* _Nonnull trace);

/// The calls that found no room.
size_t darwin_allocation_trace_lost(const darwin_allocation_trace* _Nonnull trace);

/// The return addresses of the call at `index`, innermost first and without the allocator's own, with their number in
/// `length` and the bytes the call asked for in `size`.
const uintptr_t* _Nonnull darwin_allocation_trace_call(const darwin_allocation_trace* _Nonnull trace, size_t index,
                                                       size_t* _Nonnull length, size_t* _Nonnull size);

/// Releases a stopped recording.
void darwin_allocation_trace_free(darwin_allocation_trace* _Nonnull trace);

/// Where the instruction before the return address `address` is: the path of its module, the address the module is
/// loaded at, and the symbol that holds it with the symbol's address, or null and 0. False when no module holds it.
int darwin_allocation_trace_locate(uintptr_t address, const char* _Nullable* _Nonnull module,
                                   uintptr_t* _Nonnull base, const char* _Nullable* _Nonnull symbol,
                                   uintptr_t* _Nonnull symbol_address);

/// Leaves the calls of the calling thread out of every recording until it is told otherwise, and answers what it was
/// told before: what a recording allocates to hand itself over is in no outer recording.
int darwin_allocation_trace_pause(int paused);

/// Nonzero while a recording runs. The logger reads it before anything else.
extern int darwin_allocation_trace_active;

/// Adds one call to every running recording.
void darwin_allocation_trace_add(size_t size);

#endif

#endif
