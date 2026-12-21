#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import ISO_9945_Kernel_File
    import ISO_9945
    public import String
    internal import Error
    internal import Darwin

    extension Apple.Darwin.Kernel.File.Clone {

        public enum Capability: Sendable, Equatable {

            case reflink

            case none
        }
    }

    extension Apple.Darwin.Kernel.File.Clone.Capability {

        public static func probe(
            at path: borrowing Path.Borrowed
        ) throws(Apple.Darwin.Kernel.File.Clone.Error.Syscall) -> Apple.Darwin.Kernel.File.Clone.Capability {
            try unsafe path.withUnsafePointer {
                cString throws(Apple.Darwin.Kernel.File.Clone.Error.Syscall) in
                var statfsBuf = statfs()
                let result = unsafe statfs(
                    UnsafeRawPointer(cString).assumingMemoryBound(to: CChar.self),
                    &statfsBuf
                )

                guard result == 0 else {
                    throw Apple.Darwin.Kernel.File.Clone.Error.Syscall.platform(
                        code: .posix(errno),
                        operation: .statfs
                    )
                }

                let isAPFS = withUnsafeBytes(of: statfsBuf.f_fstypename) { buf in
                    guard let base = buf.baseAddress else {
                        preconditionFailure("A tuple buffer has a base address")
                    }
                    let ptr = unsafe base.assumingMemoryBound(to: CChar.self)
                    return unsafe strcmp(ptr, "apfs") == 0
                }
                if isAPFS {
                    return .reflink
                }

                return .none
            }
        }
    }

#endif
