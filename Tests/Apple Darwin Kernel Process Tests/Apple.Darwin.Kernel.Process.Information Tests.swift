#if os(macOS)
    import Apple_Darwin_Kernel_Process
    import Darwin
    import ISO_9945_Kernel_Process
    import Testing
    import Time

    @Suite
    struct `Apple.Darwin.Kernel.Process.Information Tests` {
        typealias Information = Apple.Darwin.Kernel.Process.Information

        @Test
        func `the current process has a parent, an owner and a start`() throws {
            let information = try Information(of: .current)
            #expect(information.parent == .parent)
            #expect(information.user == ISO.`9945`.Kernel.User.ID(getuid()))
            #expect(information.state == .running)
            #expect(information.started.seconds > 0)
        }

        @Test
        func `a process that does not exist has no information`() {
            #expect(throws: Error::Error.self) { try Information(of: ISO.`9945`.Kernel.Process.ID(Int32.max)) }
        }
    }
#endif
