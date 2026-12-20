#if canImport(Darwin)
    import Darwin
    import Testing

    @_spi(Syscall) import ISO_9945
    @_spi(Syscall) @testable import Apple_Darwin_Kernel_Event
    import Apple_Darwin

    extension Apple.Darwin.Kernel.Process.Descriptor {
        enum Test {
            @Suite struct Integration {}
        }
    }

    extension Apple.Darwin.Kernel.Process.Descriptor.Test {

        static func spawn(sleeping seconds: String) -> pid_t? {
            var pid: pid_t = 0
            let arguments: [UnsafeMutablePointer<CChar>?] = unsafe [strdup("/bin/sleep"), strdup(seconds), nil]
            defer {
                unsafe free(arguments[0])
                unsafe free(arguments[1])
            }
            let result = unsafe posix_spawn(&pid, "/bin/sleep", nil, nil, arguments, environ)
            return result == 0 ? pid : nil
        }

        static func readable(_ descriptor: borrowing ISO.`9945`.Kernel.Descriptor, within milliseconds: Int32) -> Bool {
            var entry = pollfd(fd: descriptor._rawValue, events: Int16(POLLIN), revents: 0)
            return unsafe poll(&entry, 1, milliseconds) == 1 && (entry.revents & Int16(POLLIN)) != 0
        }

        static func reap(_ pid: pid_t) -> Bool {
            var status: Int32 = 0
            return unsafe waitpid(pid, &status, 0) == pid
        }
    }

    extension Apple.Darwin.Kernel.Process.Descriptor.Test.Integration {

        @Test
        func `becomes readable when the process exits`() throws {
            typealias Test = Apple.Darwin.Kernel.Process.Descriptor.Test
            let pid = try #require(Test.spawn(sleeping: "0.2"))
            let process = try Apple.Darwin.Kernel.Process.Descriptor.create(pid: .init(pid))
            let early = Test.readable(process.descriptor, within: 0)
            let late = Test.readable(process.descriptor, within: 5_000)
            #expect(!early)
            #expect(late)
            #expect(Test.reap(pid))
        }

        @Test
        func `is readable at once for a process that has already exited`() throws {
            typealias Test = Apple.Darwin.Kernel.Process.Descriptor.Test
            let pid = try #require(Test.spawn(sleeping: "0"))
            var info = unsafe siginfo_t()
            try #require(unsafe waitid(P_PID, id_t(pid), &info, WEXITED | WNOWAIT) == 0)
            let process = try Apple.Darwin.Kernel.Process.Descriptor.create(pid: .init(pid))
            let readable = Test.readable(process.descriptor, within: 0)
            #expect(readable)
            #expect(Test.reap(pid))
        }
    }
#endif
