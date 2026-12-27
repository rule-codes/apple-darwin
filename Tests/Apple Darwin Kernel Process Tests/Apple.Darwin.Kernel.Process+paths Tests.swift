#if os(macOS)
    import Apple_Darwin_Kernel_Process
    import Darwin
    import ISO_9945_Kernel_Process
    import Testing

    @Suite
    struct `Apple.Darwin.Kernel.Process+paths Tests` {
        typealias Process = Apple.Darwin.Kernel.Process

        @Test
        func `the current process has an executable and a working directory`() throws {
            #expect(try Process.executable(of: .current).string.hasPrefix("/"))
            var buffer = [CChar](repeating: 0, count: Int(MAXPATHLEN))
            let filled = buffer.withUnsafeMutableBufferPointer { unsafe getcwd($0.baseAddress, $0.count) != nil }
            #expect(filled)
            let directory = String(decoding: buffer.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }, as: UTF8.self)
            #expect(try Process.directory(of: .current).string == directory)
        }

        @Test
        func `a process that does not exist has no paths`() {
            #expect(throws: Error::Error.self) { try Process.executable(of: ISO.`9945`.Kernel.Process.ID(Int32.max)) }
            #expect(throws: Error::Error.self) { try Process.directory(of: ISO.`9945`.Kernel.Process.ID(Int32.max)) }
        }
    }
#endif
