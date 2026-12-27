#if os(macOS)
    import Apple_Darwin_Kernel_Process
    import Darwin
    import ISO_9945_Kernel_Process
    import Testing

    @Suite
    struct `Apple.Darwin.Kernel.Process.File Tests` {
        typealias File = Apple.Darwin.Kernel.Process.File

        @Test
        func `an open file is listed with whether it holds a lock`() throws {
            let name = "process-file-\(getpid())-\(Int.random(in: 0..<1_000_000))"
            let path = "/tmp/\(name)"
            let descriptor = unsafe open(path, O_WRONLY | O_CREAT, 0o600)
            defer {
                close(descriptor)
                unsafe unlink(path)
            }
            #expect(descriptor >= 0)
            let before = try File.all(openedBy: .current).first { $0.path.string.hasSuffix(name) }
            #expect(before?.lock == .unheld)
            #expect(flock(descriptor, LOCK_EX) == 0)
            let after = try File.all(openedBy: .current).first { $0.path.string.hasSuffix(name) }
            #expect(after?.lock == .held)
        }
    }
#endif
