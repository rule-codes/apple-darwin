#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    import Darwin
    @_spi(Syscall) import ISO_9945
    import Testing
    import Time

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

        @Test(arguments: [
            (5, 7, Duration.seconds(5) + .nanoseconds(7)),
            (5, 3_000_000_000, .seconds(8)),
            (5, -1, .seconds(5) - .nanoseconds(1)),
        ])
        func `a file time is its seconds and its nanoseconds, however a file system splits them`(
            seconds: Int,
            nanoseconds: Int,
            expected: Duration
        ) throws {
            let epoch = try Time.Instant(secondsSinceUnixEpoch: 0)
            #expect(Time.Instant(timespec(tv_sec: seconds, tv_nsec: nanoseconds)) - epoch == expected)
        }
    }
#endif
