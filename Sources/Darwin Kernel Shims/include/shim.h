#ifndef CDARWIN_SHIM_H
#define CDARWIN_SHIM_H

#if defined(__APPLE__)

#include "uuid_shim.h"

#include <sys/mman.h>
#include <sys/types.h>
#include <fcntl.h>
#include <dlfcn.h>
#include <mach/mach.h>
#include <sys/socket.h>
#if __has_include(<sys/vsock.h>)
#include <sys/vsock.h>
#endif

static inline int swift_shm_open(const char *name, int oflag, mode_t mode) {
    return shm_open(name, oflag, mode);
}

static inline void *swift_RTLD_MAIN_ONLY(void) {
    return RTLD_MAIN_ONLY;
}

static inline int32_t swift_RTLD_FIRST(void) {
    return RTLD_FIRST;
}

static inline void *swift_RTLD_DEFAULT(void) {
    return RTLD_DEFAULT;
}

static inline void *swift_RTLD_NEXT(void) {
    return RTLD_NEXT;
}

static inline mach_port_t swift_mach_task_self(void) {
    return mach_task_self();
}

static inline kern_return_t swift_mach_port_construct_guarded(uint64_t context, mach_port_name_t *name) {
    mach_port_options_t options = { .flags = MPO_CONTEXT_AS_GUARD };
    return mach_port_construct(mach_task_self(), &options, (mach_port_context_t)context, name);
}

#endif

#endif
