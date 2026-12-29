#if os(macOS)
    import Apple_Darwin_Kernel
    import Darwin
    @_spi(Syscall) import ISO_9945
    import ISO_9945_Kernel_File
    import Testing

    @Suite struct `ISO.9945.Kernel.File.Flush+full Tests` {

        private typealias Flush = ISO.`9945`.Kernel.File.Flush

        @Test
        func `a file is flushed to its disk, and what is not open is refused`() throws {
            try Folder.with { folder in
                try folder.write("text", to: "file")
                let raw = unsafe open(folder.name + "/file", O_RDWR | O_CLOEXEC)
                try #require(raw >= 0)
                let descriptor = ISO.`9945`.Kernel.Descriptor(_rawValue: raw)
                try Flush.fullFsync(descriptor)
                try Flush.barrierFsync(descriptor)
                try Flush.data(descriptor)
                try Flush.full(descriptor)
                try Flush.barrier(descriptor)
            }
            #expect(throws: Flush.Error.self) { try Flush.fullFsync(ISO.`9945`.Kernel.Descriptor.invalid) }
            #expect(throws: Flush.Error.self) { try Flush.barrierFsync(ISO.`9945`.Kernel.Descriptor.invalid) }
        }
    }
#endif
