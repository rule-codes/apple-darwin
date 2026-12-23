#if canImport(Darwin)

    @_spi(Syscall) public import ISO_9945
    public import Apple_Darwin
    public import String
    internal import Darwin

    extension Apple.Darwin.Kernel.File.Flags {

        public static func get(
            path: borrowing Path.Borrowed,
            resolution: Apple.Darwin.Kernel.File.Resolution = .follow
        ) throws(Error) -> Options {
            try unsafe path.withUnsafePointer { pointer throws(Error) in
                let cPath = unsafe UnsafeRawPointer(pointer).assumingMemoryBound(to: CChar.self)
                var metadata = PlatformStat()
                let status =
                    switch resolution {
                    case .follow: unsafe stat(cPath, &metadata)
                    case .link: unsafe lstat(cPath, &metadata)
                    }
                guard status == 0 else { throw .current() }
                return Options(rawValue: metadata.st_flags)
            }
        }

        public static func get(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Error) -> Options {
            var metadata = PlatformStat()
            guard unsafe fstat(descriptor._rawValue, &metadata) == 0 else { throw .current() }
            return Options(rawValue: metadata.st_flags)
        }
    }

#endif
