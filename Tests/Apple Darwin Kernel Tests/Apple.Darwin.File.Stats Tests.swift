#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    import Darwin
    @_spi(Syscall) import ISO_9945
    import Standard_Library_Extensions_Test_Support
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
        @Test(.hang)
        func `a descriptor whose device number is negative stats without trapping`() throws {
            let raw = socket(AF_UNIX, SOCK_STREAM, 0)
            try #require(raw >= 0)
            let socket = ISO.`9945`.Kernel.Descriptor(_rawValue: raw)

            let stats = try Apple.Darwin.File.Stats.get(socket)

            #expect(stats.device.rawValue == UInt64(UInt32(bitPattern: -1)))
        }

        #if os(macOS)
            @Test
            func `a link is followed or read itself, and a file is as old as it was made`() throws {
                try Folder.with { folder in
                    try folder.write("contents", to: "file")
                    try #require(unsafe symlink("file", folder.name + "/link") == 0)
                    let link = try folder.path("link")

                    let followed = try Apple.Darwin.File.Stats.get(path: link)
                    let file = try Apple.Darwin.File.Stats.get(path: folder.path("file"))
                    let itself = try Apple.Darwin.File.Stats.lget(path: link)

                    #expect(followed == file)
                    #expect(file.size == ISO.`9945`.Kernel.File.Size(8))
                    #expect(file.birthtime <= file.modificationTime)
                    #expect(itself.inode != file.inode)
                    #expect(throws: ISO.`9945`.Kernel.File.Stats.Error.self) {
                        _ = try Apple.Darwin.File.Stats.lget(path: folder.path("missing"))
                    }
                }
            }
        #endif

        @Test(arguments: [
            (5, 7, Duration.seconds(5) + .nanoseconds(7)),
            (5, 3_000_000_000, .seconds(8)),
            (5, -1, .seconds(5) - .nanoseconds(1)),
        ])
        func `a file time is its seconds and its nanoseconds, however a file system splits them`(
            seconds: Int,
            nanoseconds: Int,
            expected: Duration
        ) {
            let epoch = Time.Instant(secondsSinceUnixEpoch: 0)
            #expect(Time.Instant(timespec(tv_sec: seconds, tv_nsec: nanoseconds)) - epoch == expected)
        }
    }
#endif
