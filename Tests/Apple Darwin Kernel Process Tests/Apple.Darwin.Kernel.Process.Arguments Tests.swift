#if os(macOS)
    import Apple_Darwin_Kernel_Process
    import ISO_9945_Kernel_Process
    import Testing

    @Suite
    struct `Apple.Darwin.Kernel.Process.Arguments Tests` {
        typealias Arguments = Apple.Darwin.Kernel.Process.Arguments

        static func buffer(count: UInt8, _ strings: [String]) -> [UInt8] {
            var bytes: [UInt8] = [count, 0, 0, 0]
            bytes += Array("/usr/bin/example".utf8) + [0, 0, 0]
            for string in strings { bytes += Array(string.utf8) + [0] }
            return bytes
        }

        @Test
        func `arguments and environment are split`() {
            let arguments = Arguments(procargs: Self.buffer(count: 3, ["example", "", "--flag", "HOME=/tmp/sample", "", "extra=1"]))
            #expect(arguments?.values == ["example", "", "--flag"])
            #expect(arguments?.environment == ["HOME=/tmp/sample"])
        }

        @Test
        func `a buffer cut short is refused`() {
            #expect(Arguments(procargs: Self.buffer(count: 4, ["example"])) == nil)
            #expect(Arguments(procargs: [1, 0]) == nil)
        }

        @Test
        func `the current process has arguments`() throws {
            let arguments = try Arguments(of: .current)
            #expect(arguments.values.first?.isEmpty == false)
        }
    }
#endif
