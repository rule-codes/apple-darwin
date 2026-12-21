#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import ISO_9945_Kernel_File
    public import ISO_9945
    public import String
    internal import Error
    internal import Darwin

    extension Apple.Darwin.Kernel.File.Clone {

        public enum Metadata {}
    }

    extension Apple.Darwin.Kernel.File.Clone.Metadata {

        public static func size(
            at path: borrowing Path.Borrowed
        ) throws(Apple.Darwin.Kernel.File.Clone.Error.Syscall) -> ISO.`9945`.Kernel.File.Size {
            try unsafe path.withUnsafePointer {
                cString throws(Apple.Darwin.Kernel.File.Clone.Error.Syscall) in
                var statBuf = stat()
                let result = unsafe stat(
                    UnsafeRawPointer(cString).assumingMemoryBound(to: CChar.self),
                    &statBuf
                )

                guard result == 0 else {
                    throw Apple.Darwin.Kernel.File.Clone.Error.Syscall.platform(
                        code: .posix(errno),
                        operation: .stat
                    )
                }

                return .init(Int64(statBuf.st_size))
            }
        }
    }

#endif
