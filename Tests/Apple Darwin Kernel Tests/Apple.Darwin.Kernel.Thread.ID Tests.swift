#if canImport(Darwin)
    import Apple_Darwin_Kernel
    import Darwin
    import Testing

    @Suite struct `Apple.Darwin.Kernel.Thread.ID Tests` {

        @Test
        func `the current thread is the one its port names`() {
            let current = Apple.Darwin.Kernel.Thread.ID.current
            let expected = unsafe pthread_mach_thread_np(pthread_self())
            #expect(current.rawValue == expected)
            #expect(current.description == "mach_port(\(expected))")
        }
    }
#endif
