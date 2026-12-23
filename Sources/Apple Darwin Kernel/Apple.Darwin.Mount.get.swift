#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Error
    @_spi(Syscall) public import ISO_9945
    public import String
    internal import Darwin

    extension Apple.Darwin.Mount {

        public init(containing path: borrowing Path.Borrowed) throws(Error::Error) {
            self = try unsafe path.withUnsafePointer { cString throws(Error::Error) in
                var buffer = statfs()
                guard unsafe statfs(UnsafeRawPointer(cString).assumingMemoryBound(to: CChar.self), &buffer) == 0 else {
                    throw Error::Error(code: .posix(errno))
                }
                return Self(buffer)
            }
        }

        public init(containing descriptor: borrowing ISO.`9945`.Kernel.Descriptor) throws(Error::Error) {
            var buffer = statfs()
            guard unsafe fstatfs(descriptor._rawValue, &buffer) == 0 else {
                throw Error::Error(code: .posix(errno))
            }
            self.init(buffer)
        }

        public static func all() throws(Error::Error) -> [Self] {
            var count = getfsstat(nil, 0, MNT_NOWAIT)
            while count >= 0 {
                let capacity = Int(count) + 1
                var buffers = Array(repeating: statfs(), count: capacity)
                count = unsafe getfsstat(&buffers, Int32(capacity * MemoryLayout<statfs>.stride), MNT_NOWAIT)
                if count >= 0, Int(count) < capacity {
                    return buffers.prefix(Int(count)).map { Self($0) }
                }
            }
            throw Error::Error(code: .posix(errno))
        }

        private init(_ buffer: statfs) {
            let id = buffer.f_fsid.val
            self.init(
                id: ISO.`9945`.Kernel.File.System.ID(
                    _unchecked: UInt64(UInt32(bitPattern: id.0)) | UInt64(UInt32(bitPattern: id.1)) << 32
                ),
                kind: Swift::String(decoding: Self.bytes(of: buffer.f_fstypename), as: UTF8.self),
                point: Path(Self.bytes(of: buffer.f_mntonname).span),
                source: Swift::String(decoding: Self.bytes(of: buffer.f_mntfromname), as: UTF8.self),
                owner: ISO.`9945`.Kernel.User.ID(_unchecked: buffer.f_owner),
                options: Options(rawValue: buffer.f_flags)
            )
        }

        private static func bytes(of name: some BitwiseCopyable) -> [UInt8] {
            withUnsafeBytes(of: name) { unsafe Array($0.prefix { $0 != 0 }) }
        }
    }

#endif
