#if os(macOS)
    import Apple_Darwin_Kernel_Process
    import ISO_9945_Kernel_Process
    import Testing

    @Suite
    struct `Apple.Darwin.Kernel.Process+all Tests` {
        @Test
        func `the current process is listed`() throws {
            #expect(try Apple.Darwin.Kernel.Process.all().contains(.current))
        }
    }
#endif
