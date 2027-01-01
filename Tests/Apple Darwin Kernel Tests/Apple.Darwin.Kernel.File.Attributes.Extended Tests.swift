#if os(macOS)
    import Apple_Darwin_Kernel
    import Darwin
    import Error
    @_spi(Syscall) import ISO_9945
    import Path
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite struct `Apple.Darwin.Kernel.File.Attributes.Extended Tests` {

        private typealias Extended = Apple.Darwin.Kernel.File.Attributes.Extended

        private static func descriptor(_ folder: Folder, _ file: String) throws -> ISO.`9945`.Kernel.Descriptor {
            let raw = unsafe open(folder.name + "/" + file, O_RDWR | O_CLOEXEC)
            try #require(raw >= 0)
            return ISO.`9945`.Kernel.Descriptor(_rawValue: raw)
        }

        @Test
        func `attributes are set, listed, read and removed by path`() throws {
            try Folder.with { folder in
                try folder.write("text", to: "file")
                let path = try folder.path("file")
                let value: [UInt8] = [1, 0, 255]
                try value.withUnsafeBytes { try unsafe Extended.set(name: "codes.rule.a", value: $0, path: path.view) }
                try [UInt8]().withUnsafeBytes { try unsafe Extended.set(name: "codes.rule.b", value: $0, path: path.view) }

                let names = try Extended.list(path: path.view).filter { $0.hasPrefix("codes.rule.") }
                #expect(names.sorted() == ["codes.rule.a", "codes.rule.b"])
                #expect(try Extended.get(name: "codes.rule.a", path: path.view) == value)
                #expect(try Extended.get(name: "codes.rule.b", path: path.view) == [])

                try Extended.remove(name: "codes.rule.a", path: path.view)
                #expect(try !Extended.list(path: path.view).contains("codes.rule.a"))
                let error = #expect(throws: Extended.Error.self) {
                    _ = try Extended.get(name: "codes.rule.a", path: path.view)
                }
                #expect(error?.code == Extended.Error.notFound.code)
            }
        }

        @Test(.hang)
        func `all attributes of one file are copied to another`() throws {
            try Folder.with { folder in
                try folder.write("one", to: "one")
                try folder.write("two", to: "two")
                let source = try Self.descriptor(folder, "one")
                let destination = try Self.descriptor(folder, "two")
                let value: [UInt8] = [7, 8, 9]
                try value.withUnsafeBytes { try unsafe Extended.set(name: "codes.rule.a", value: $0, source) }

                try Extended.copyAll(from: source, to: destination)

                #expect(try Extended.list(destination).contains("codes.rule.a"))
                #expect(try Extended.get(name: "codes.rule.a", destination) == value)
                try Extended.remove(name: "codes.rule.a", destination)
                #expect(try !Extended.list(destination).contains("codes.rule.a"))
                #expect(try Extended.get(name: "codes.rule.a", source) == value)
            }
        }
    }
#endif
