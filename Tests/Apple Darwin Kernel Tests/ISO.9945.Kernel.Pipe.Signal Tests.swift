#if canImport(Darwin)
    import Apple_Darwin_Kernel
    import Darwin
    @_spi(Syscall) import ISO_9945
    import Testing

    @Suite struct `ISO.9945.Kernel.Pipe.Signal Tests` {

        @Test
        func `a write to a pipe that nobody reads is an error and no signal`() throws {
            var ends: [Int32] = [-1, -1]
            try #require(unsafe pipe(&ends) == 0)
            let writer = ISO.`9945`.Kernel.Descriptor(_rawValue: ends[1])
            try ISO.`9945`.Kernel.Pipe.Signal.suppress(writer)
            #expect(close(ends[0]) == 0)
            let written = unsafe write(ends[1], [1], 1)
            let code = errno
            #expect(written == -1)
            #expect(code == EPIPE)
        }

        @Test
        func `a descriptor that is not open is refused`() {
            #expect(throws: ISO.`9945`.Kernel.File.Control.Error.self) {
                try ISO.`9945`.Kernel.Pipe.Signal.suppress(ISO.`9945`.Kernel.Descriptor.invalid)
            }
        }
    }
#endif
