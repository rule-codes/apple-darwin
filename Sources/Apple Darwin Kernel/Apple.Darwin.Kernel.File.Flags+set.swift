#if canImport(Darwin)

    @_spi(Syscall) public import ISO_9945
    public import Apple_Darwin
    public import String
    internal import Darwin

    extension Apple.Darwin.Kernel.File.Flags {

        public static func set(
            _ options: Options,
            path: borrowing Path.Borrowed,
            resolution: Apple.Darwin.Kernel.File.Resolution = .follow
        ) throws(Error) {
            try unsafe path.withUnsafePointer { pointer throws(Error) in
                let cPath = unsafe UnsafeRawPointer(pointer).assumingMemoryBound(to: CChar.self)
                let status =
                    switch resolution {
                    case .follow: unsafe chflags(cPath, UInt32(options))
                    case .link: unsafe lchflags(cPath, UInt32(options))
                    }
                guard status == 0 else { throw .current() }
            }
        }

        public static func set(
            _ options: Options,
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Error) {
            guard fchflags(descriptor._rawValue, UInt32(options)) == 0 else { throw .current() }
        }
    }

#endif
