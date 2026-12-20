#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    import Testing

    @testable import Apple_Darwin_Kernel

    extension Apple.Darwin.Kernel.Thread.Name {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension Apple.Darwin.Kernel.Thread.Name.Test.Unit {
        @Test
        func `the limit is MAXTHREADNAMESIZE less its NUL`() {
            #expect(Apple.Darwin.Kernel.Thread.Name.limit == 63)
        }

        @Test
        func `a short name is kept as given`() throws {
            let name = try Apple.Darwin.Kernel.Thread.Name("worker")
            #expect(name.rawValue == "worker")
        }
    }

    extension Apple.Darwin.Kernel.Thread.Name.Test.`Edge Case` {
        @Test
        func `a name longer than the limit is refused with its length`() {
            let text = Swift.String(repeating: "n", count: Apple.Darwin.Kernel.Thread.Name.limit + 1)
            #expect(throws: Apple.Darwin.Kernel.Thread.Name.Error.tooLong(length: 64)) {
                try Apple.Darwin.Kernel.Thread.Name(text)
            }
        }

        @Test
        func `the limit counts UTF-8 bytes, not characters`() {
            let text = Swift.String(repeating: "é", count: 32)
            #expect(throws: Apple.Darwin.Kernel.Thread.Name.Error.tooLong(length: 64)) {
                try Apple.Darwin.Kernel.Thread.Name(text)
            }
        }

        @Test
        func `a name with a NUL is refused`() {
            #expect(throws: Apple.Darwin.Kernel.Thread.Name.Error.containsNul) {
                try Apple.Darwin.Kernel.Thread.Name("a\u{0}b")
            }
        }
    }
#endif
