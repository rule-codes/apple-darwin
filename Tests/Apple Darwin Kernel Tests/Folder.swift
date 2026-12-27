#if os(macOS)
    import Darwin
    import Path
    import Testing

    struct Folder {
        let name: String

        static func with(_ body: (Folder) throws -> Void) throws {
            var template = Array("/tmp/apple-darwin-XXXXXX".utf8CString)
            let made = template.withUnsafeMutableBufferPointer { unsafe mkdtemp($0.baseAddress!) != nil }
            try #require(made)
            let folder = Folder(name: String(decoding: template.dropLast().map(UInt8.init(bitPattern:)), as: UTF8.self))
            defer { folder.remove() }
            try body(folder)
        }

        func path(_ file: String) throws -> Path {
            try Path(validating: name + "/" + file)
        }

        func write(_ text: String, to file: String) throws {
            let descriptor = unsafe open(name + "/" + file, O_CREAT | O_TRUNC | O_WRONLY, 0o600)
            try #require(descriptor >= 0)
            defer { close(descriptor) }
            let bytes = Array(text.utf8)
            let written = unsafe Darwin.write(descriptor, bytes, bytes.count)
            try #require(written == bytes.count)
        }

        func read(_ file: String) throws -> String {
            let descriptor = unsafe open(name + "/" + file, O_RDONLY)
            try #require(descriptor >= 0)
            defer { close(descriptor) }
            var bytes = [UInt8](repeating: 0, count: 4096)
            let count = unsafe Darwin.read(descriptor, &bytes, bytes.count)
            try #require(count >= 0)
            return String(decoding: bytes.prefix(count), as: UTF8.self)
        }

        private func remove() {
            guard let entries = unsafe opendir(name) else { return }
            while let entry = unsafe readdir(entries) {
                let length = Int(unsafe entry.pointee.d_namlen)
                let file = unsafe withUnsafeBytes(of: &entry.pointee.d_name) { bytes in
                    unsafe String(decoding: bytes.prefix(length), as: UTF8.self)
                }
                if file != ".", file != ".." { _ = unsafe unlink(name + "/" + file) }
            }
            unsafe closedir(entries)
            _ = unsafe rmdir(name)
        }
    }
#endif
