#if os(macOS)
    import Apple_Darwin_Kernel_Process
    import ISO_9945_Kernel_Process
    import Testing

    @Suite
    struct `Apple.Darwin.Kernel.Process.Task Tests` {
        typealias Task = Apple.Darwin.Kernel.Process.Task

        @Test
        func `the current process has memory and a thread`() throws {
            let task = try Task(of: .current)
            #expect(task.resident > .zero)
            #expect(task.virtual >= task.resident)
            #expect(task.threads > .zero)
        }

        @Test
        func `a process that does not exist has no task`() {
            #expect(throws: Error::Error.self) { try Task(of: ISO.`9945`.Kernel.Process.ID(Int32.max)) }
        }
    }
#endif
