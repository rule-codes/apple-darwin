#if os(macOS)
    import Apple_Darwin_Kernel_Process
    import ISO_9945_Kernel_Process
    import Testing

    @Suite
    struct `Apple.Darwin.Kernel.Process.Storage Tests` {
        typealias Storage = Apple.Darwin.Kernel.Process.Storage

        @Test
        func `two readings never go down`() throws {
            let before = try Storage(of: .current)
            let after = try Storage(of: .current)
            #expect(after.read >= before.read)
            #expect(after.written >= before.written)
        }

        @Test
        func `a process that does not exist has no storage`() {
            #expect(throws: Error::Error.self) { try Storage(of: ISO.`9945`.Kernel.Process.ID(Int32.max)) }
        }
    }
#endif
