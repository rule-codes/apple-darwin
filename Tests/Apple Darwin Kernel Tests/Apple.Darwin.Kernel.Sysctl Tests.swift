#if canImport(Darwin)
    import Apple_Darwin_Kernel
    import Darwin
    import Error
    import Testing

    @Suite struct `Apple.Darwin.Kernel.Sysctl Tests` {

        private typealias Sysctl = Apple.Darwin.Kernel.Sysctl

        @Test
        func `the page size reads as the C library states it`() throws {
            #expect(try Sysctl.byName("hw.pagesize", as: Int64.self) == Int64(getpagesize()))
        }

        @Test
        func `a name that is not there is an error`() {
            let error = #expect(throws: Sysctl.Error.self) {
                _ = try Sysctl.byName("rule.codes.missing", as: Int32.self)
            }
            #expect(error?.code == .posix(ENOENT))
        }

        @Test
        func `a value that does not fit its type is an error`() {
            let error = #expect(throws: Sysctl.Error.self) { _ = try Sysctl.byName("hw.memsize", as: UInt8.self) }
            #expect(error?.code == .posix(ENOMEM))
        }
    }
#endif
