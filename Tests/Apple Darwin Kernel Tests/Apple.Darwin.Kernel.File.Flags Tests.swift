#if os(macOS)
    import Darwin
    import Error
    @_spi(Syscall) import ISO_9945
    import Path
    import Standard_Library_Extensions_Test_Support
    import Testing

    import Apple_Darwin_Kernel

    private typealias Flags = Apple.Darwin.Kernel.File.Flags

    @Suite struct `Apple.Darwin.Kernel.File.Flags Tests` {}

    private func withFile(_ body: (String) throws -> Void) throws {
        var template = Array("/tmp/apple-darwin-flags-XXXXXX".utf8CString)
        let made = template.withUnsafeMutableBufferPointer { unsafe mkstemp($0.baseAddress!) }
        try #require(made >= 0)
        close(made)
        let name = String(decoding: template.dropLast().map(UInt8.init(bitPattern:)), as: UTF8.self)
        defer {
            unsafe chflags(name, 0)
            unsafe unlink(name)
        }
        try body(name)
    }

    extension `Apple.Darwin.Kernel.File.Flags Tests` {
        @Test
        func `each flag is its own bit, as the SDK states it`() {
            let all: [Flags.Options] = [
                .noDump, .userImmutable, .userAppendOnly, .opaque, .compressed, .tracked, .dataVault, .hidden,
                .archived, .systemImmutable, .systemAppendOnly, .restricted, .noUnlink, .firmLink, .dataless,
            ]
            var seen: Flags.Options = []

            for options in all {
                #expect(!options.isEmpty)
                #expect(seen.isDisjoint(with: options))
                seen.formUnion(options)
            }
            #expect(Flags.Options.userImmutable.rawValue == UInt32(UF_IMMUTABLE))
            #expect(Flags.Options.systemImmutable.rawValue == UInt32(SF_IMMUTABLE))
        }

        @Test
        func `the user's immutable flag is set, read and cleared by path`() throws {
            try withFile { name in
                let path = try Path(validating: name)

                try Flags.set(.userImmutable, path: path.view)
                #expect(try Flags.get(path: path.view).contains(.userImmutable))

                try Flags.set([], path: path.view)
                #expect(try !Flags.get(path: path.view).contains(.userImmutable))
            }
        }

        @Test(.hang)
        func `flags are set and read by descriptor`() throws {
            try withFile { name in
                let raw = unsafe open(name, O_RDONLY)
                try #require(raw >= 0)
                let descriptor = ISO.`9945`.Kernel.Descriptor(_rawValue: raw)

                try Flags.set(.hidden, descriptor)

                #expect(try Flags.get(descriptor).contains(.hidden))
            }
        }

        @Test(.hang)
        func `an immutable file refuses a write and a delete`() throws {
            try withFile { name in
                let path = try Path(validating: name)
                try Flags.set(.userImmutable, path: path.view)

                let opened = unsafe open(name, O_WRONLY)
                let openError = errno
                #expect(opened == -1)
                #expect(openError == EPERM)

                let removed = unsafe unlink(name)
                let removeError = errno
                #expect(removed == -1)
                #expect(removeError == EPERM)
            }
        }

        @Test
        func `a link keeps its own flags apart from its target's`() throws {
            try withFile { name in
                let linkName = name + ".link"
                let linked = unsafe symlink(name, linkName)
                try #require(linked == 0)
                defer { unsafe unlink(linkName) }
                let link = try Path(validating: linkName)
                let target = try Path(validating: name)

                try Flags.set(.hidden, path: link.view, resolution: .link)

                #expect(try Flags.get(path: link.view, resolution: .link).contains(.hidden))
                #expect(try !Flags.get(path: link.view).contains(.hidden))
                #expect(try !Flags.get(path: target.view).contains(.hidden))
            }
        }

        @Test
        func `a missing file is not found`() throws {
            let path = try Path(validating: "/tmp/apple-darwin-flags-absent/file")

            #expect(throws: Flags.Error.notFound) {
                _ = try Flags.get(path: path.view)
            }
            #expect(throws: Flags.Error.notFound) {
                try Flags.set([], path: path.view)
            }
        }
    }
#endif
