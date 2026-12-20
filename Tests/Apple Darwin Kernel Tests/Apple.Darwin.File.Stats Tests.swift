#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    import Darwin
    @_spi(Syscall) import ISO_9945
    import Testing

    @testable import Apple_Darwin_Kernel

    extension Apple.Darwin.File.Stats {
        @Suite
        struct Test {
            @Suite struct `Edge Case` {}
        }
    }

    extension Apple.Darwin.File.Stats.Test.`Edge Case` {
        @Test(.timeLimit(.minutes(1)))
        func `a descriptor whose device number is negative stats without trapping`() throws {
            let raw = socket(AF_UNIX, SOCK_STREAM, 0)
            try #require(raw >= 0)
            let socket = ISO.`9945`.Kernel.Descriptor(_rawValue: raw)

            let stats = try Apple.Darwin.File.Stats.get(socket)

            #expect(stats.device.rawValue == UInt64(UInt32(bitPattern: -1)))
        }
    }
#endif
