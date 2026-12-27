#if os(macOS)
    import Apple_Darwin_Kernel
    import Darwin
    import Error
    import ISO_9945
    import Path
    import Testing

    @Suite struct `Apple.Darwin.Kernel.File.Clone Tests` {

        private typealias Clone = Apple.Darwin.Kernel.File.Clone

        private static func code(_ error: Clone.Error.Syscall?) -> Error::Error.Code? {
            guard case .platform(let code, _) = error else { return nil }
            return code
        }

        @Test
        func `each way to copy gives a file with the same contents`() throws {
            try Folder.with { folder in
                try folder.write("contents", to: "source")
                let source = try folder.path("source")
                let cloned = try folder.path("cloned")
                let copied = try folder.path("copied")
                let data = try folder.path("data")
                let duplicate = try folder.path("duplicate")

                #expect(try Clone.Clonefile.attempt(source: source.view, destination: cloned.view))
                try Clone.Copyfile.clone(source: source.view, destination: copied.view)
                try Clone.Copyfile.data(source: source.view, destination: data.view)
                try Apple.Darwin.Kernel.Copy.Clone.file(from: source.view, to: duplicate.view)

                for name in ["cloned", "copied", "data", "duplicate"] {
                    #expect(try folder.read(name) == "contents")
                }
                #expect(try Clone.Metadata.size(at: cloned.view) == ISO.`9945`.Kernel.File.Size(8))
            }
        }

        @Test
        func `no way to copy writes over a file that exists`() throws {
            try Folder.with { folder in
                try folder.write("new", to: "source")
                try folder.write("old", to: "taken")
                let source = try folder.path("source")
                let taken = try folder.path("taken")

                let cloned = #expect(throws: Clone.Error.Syscall.self) {
                    _ = try Clone.Clonefile.attempt(source: source.view, destination: taken.view)
                }
                let copied = #expect(throws: Clone.Error.Syscall.self) {
                    try Clone.Copyfile.clone(source: source.view, destination: taken.view)
                }
                let data = #expect(throws: Clone.Error.Syscall.self) {
                    try Clone.Copyfile.data(source: source.view, destination: taken.view)
                }
                #expect(throws: ISO.`9945`.Kernel.Copy.Error.self) {
                    try Apple.Darwin.Kernel.Copy.Clone.file(from: source.view, to: taken.view)
                }
                #expect(Self.code(cloned) == .posix(EEXIST))
                #expect(Self.code(copied) == .posix(EEXIST))
                #expect(Self.code(data) == .posix(EEXIST))
                #expect(try folder.read("taken") == "old")
            }
        }

        @Test
        func `the size of a file that is not there is an error`() throws {
            try Folder.with { folder in
                let missing = try folder.path("missing")
                let error = #expect(throws: Clone.Error.Syscall.self) { _ = try Clone.Metadata.size(at: missing.view) }
                #expect(Self.code(error) == .posix(ENOENT))
            }
        }
    }
#endif
