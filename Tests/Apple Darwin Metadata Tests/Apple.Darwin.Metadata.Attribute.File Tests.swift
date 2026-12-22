#if os(macOS)
    import Apple_Darwin_Kernel
    import Apple_Darwin_Metadata
    import Darwin
    import Foundation
    @_spi(Syscall) import ISO_9945
    import Plist
    import String
    import Testing

    extension `Apple.Darwin.Metadata.Attribute Tests`.Test {
        @Suite struct File {}
    }

    extension `Apple.Darwin.Metadata.Attribute Tests`.Test.File {

        @Test
        func `each attribute is written, read back as the same value and removed`() throws {
            let path = try Self.temporary()
            defer { _ = unsafe unlink(path) }

            try Path.scope(path) { (p: borrowing Path.Borrowed) throws(Apple.Darwin.Metadata.Error) in
                try Apple.Darwin.Metadata.Attribute.kMDItemTitle.write("Title", path: p)
                try Apple.Darwin.Metadata.Attribute.kMDItemDescription.write("Café notes", path: p)
                try Apple.Darwin.Metadata.Attribute.kMDItemAuthors.write(["Ada", "Bo"], path: p)
                try Apple.Darwin.Metadata.Attribute.kMDItemRecipients.write(["Cy"], path: p)

                #expect(try Apple.Darwin.Metadata.Attribute.kMDItemTitle.read(path: p) == "Title")
                #expect(try Apple.Darwin.Metadata.Attribute.kMDItemDescription.read(path: p) == "Café notes")
                #expect(try Apple.Darwin.Metadata.Attribute.kMDItemAuthors.read(path: p) == ["Ada", "Bo"])
                #expect(try Apple.Darwin.Metadata.Attribute.kMDItemRecipients.read(path: p) == ["Cy"])

                try Apple.Darwin.Metadata.Attribute.kMDItemTitle.remove(path: p)
                try Apple.Darwin.Metadata.Attribute.kMDItemDescription.remove(path: p)
                try Apple.Darwin.Metadata.Attribute.kMDItemAuthors.remove(path: p)
                try Apple.Darwin.Metadata.Attribute.kMDItemRecipients.remove(path: p)

                #expect(throws: Apple.Darwin.Metadata.Error.self) {
                    try Apple.Darwin.Metadata.Attribute.kMDItemTitle.read(path: p)
                }
            }
        }

        @Test
        func `the bytes written equal the system's binary property list`() throws {
            let path = try Self.temporary()
            defer { _ = unsafe unlink(path) }

            let systemTitle = try Self.system("Title")
            let systemDescription = try Self.system("Café notes")
            let systemAuthors = try Self.system(["Ada", "Bo"])

            try Path.scope(path) { (p: borrowing Path.Borrowed) throws(Apple.Darwin.Metadata.Error) in
                try Apple.Darwin.Metadata.Attribute.kMDItemTitle.write("Title", path: p)
                try Apple.Darwin.Metadata.Attribute.kMDItemDescription.write("Café notes", path: p)
                try Apple.Darwin.Metadata.Attribute.kMDItemAuthors.write(["Ada", "Bo"], path: p)
            }

            try Path.scope(path) { (p: borrowing Path.Borrowed) throws(Apple.Darwin.Kernel.File.Attributes.Extended.Error) in
                let title = try Apple.Darwin.Kernel.File.Attributes.Extended.get(
                    name: "com.apple.metadata:kMDItemTitle",
                    path: p
                )
                let description = try Apple.Darwin.Kernel.File.Attributes.Extended.get(
                    name: "com.apple.metadata:kMDItemDescription",
                    path: p
                )
                let authors = try Apple.Darwin.Kernel.File.Attributes.Extended.get(
                    name: "com.apple.metadata:kMDItemAuthors",
                    path: p
                )

                #expect(title == Fixture.title)
                #expect(title == systemTitle)
                #expect(description == systemDescription)
                #expect(authors == Fixture.authors)
                #expect(authors == systemAuthors)
            }
        }

        @Test
        func `a list the system wrote reads as texts and is written back as the same bytes`() throws {
            let path = try Self.temporary()
            defer { _ = unsafe unlink(path) }

            try (URL(fileURLWithPath: path) as NSURL).setResourceValue(["Ada", "Bo"], forKey: .tagNamesKey)

            let tags = Apple.Darwin.Metadata.Attribute<[Swift::String]>(name: "_kMDItemUserTags")
            let name = tags.extended.name
            let system = try Path.scope(path) { (p: borrowing Path.Borrowed) throws(Apple.Darwin.Kernel.File.Attributes.Extended.Error) in
                try Apple.Darwin.Kernel.File.Attributes.Extended.get(name: name, path: p)
            }

            try Path.scope(path) { (p: borrowing Path.Borrowed) throws(Apple.Darwin.Metadata.Error) in
                let value = try tags.read(path: p)
                #expect(value.count == 2)
                try tags.remove(path: p)
                try tags.write(value, path: p)
            }

            let written = try Path.scope(path) { (p: borrowing Path.Borrowed) throws(Apple.Darwin.Kernel.File.Attributes.Extended.Error) in
                try Apple.Darwin.Kernel.File.Attributes.Extended.get(name: name, path: p)
            }
            #expect(written == system)
        }

        @Test
        func `a text the system wrote is written back as the same bytes`() throws {
            let path = try Self.temporary()
            defer { _ = unsafe unlink(path) }

            try (URL(fileURLWithPath: path) as NSURL).setResourceValue(true, forKey: .isExcludedFromBackupKey)

            let excluded = Apple.Darwin.Metadata.Attribute<Swift::String>(name: "com_apple_backup_excludeItem")
            let name = excluded.extended.name
            let system = try Path.scope(path) { (p: borrowing Path.Borrowed) throws(Apple.Darwin.Kernel.File.Attributes.Extended.Error) in
                try Apple.Darwin.Kernel.File.Attributes.Extended.get(name: name, path: p)
            }

            try Path.scope(path) { (p: borrowing Path.Borrowed) throws(Apple.Darwin.Metadata.Error) in
                let value = try excluded.read(path: p)
                #expect(value == "com.apple.backupd")
                try excluded.remove(path: p)
                try excluded.write(value, path: p)
            }

            let written = try Path.scope(path) { (p: borrowing Path.Borrowed) throws(Apple.Darwin.Kernel.File.Attributes.Extended.Error) in
                try Apple.Darwin.Kernel.File.Attributes.Extended.get(name: name, path: p)
            }
            #expect(written == system)
        }

        @Test
        func `a value of another kind is a typed error`() throws {
            let path = try Self.temporary()
            defer { _ = unsafe unlink(path) }

            try Path.scope(path) { (p: borrowing Path.Borrowed) throws(Apple.Darwin.Metadata.Error) in
                try Apple.Darwin.Metadata.Attribute.kMDItemTitle.write("Title", path: p)
                let authors = Apple.Darwin.Metadata.Attribute<[Swift::String]>(name: "kMDItemTitle")
                do throws(Apple.Darwin.Metadata.Error) {
                    _ = try authors.read(path: p)
                    Issue.record("a string was read as a list")
                } catch {
                    guard case .plist = error else { throw error }
                }
            }
        }
    }

    extension `Apple.Darwin.Metadata.Attribute Tests`.Test.File {

        static func system(_ value: Any) throws -> [UInt8] {
            let data = try PropertyListSerialization.data(fromPropertyList: value, format: .binary, options: 0)
            return [UInt8](data)
        }

        static func temporary() throws -> Swift::String {
            var template = Array("/tmp/metadata-XXXXXX".utf8CString)
            let fd = template.withUnsafeMutableBufferPointer { unsafe mkstemp($0.baseAddress!) }
            try #require(fd >= 0)
            close(fd)
            return template.withUnsafeBufferPointer { unsafe Swift::String(cString: $0.baseAddress!) }
        }
    }
#endif
