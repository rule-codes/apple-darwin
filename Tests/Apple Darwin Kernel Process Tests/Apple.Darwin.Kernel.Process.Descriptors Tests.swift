#if os(macOS)
    import Apple_Darwin_Kernel_Process
    import Darwin
    import ISO_9945_Kernel_Process
    import Testing

    @Suite
    struct `Apple.Darwin.Kernel.Process.Descriptors Tests` {
        typealias Descriptors = Apple.Darwin.Kernel.Process.Descriptors

        @Test
        func `open descriptors are counted`() throws {
            let opened = (0..<64 as Range<Int32>).map { _ in dup(0) }
            defer { for descriptor in opened { close(descriptor) } }
            #expect(opened.allSatisfy { $0 >= 0 })
            #expect(try Descriptors(of: .current).count >= Cardinal(UInt(65)))
        }

        @Test
        func `a process that does not exist has no descriptors`() {
            #expect(throws: Error::Error.self) { try Descriptors(of: ISO.`9945`.Kernel.Process.ID(Int32.max)) }
        }
    }
#endif
