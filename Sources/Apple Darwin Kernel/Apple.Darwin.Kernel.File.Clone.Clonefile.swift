#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import ISO_9945_Kernel_File
    import ISO_9945
    public import String
    internal import Error
    internal import Darwin

    extension Apple.Darwin.Kernel.File.Clone {

        public enum Clonefile {}
    }

    extension Apple.Darwin.Kernel.File.Clone.Clonefile {

        public static func attempt(
            source: borrowing Path.Borrowed,
            destination: borrowing Path.Borrowed
        ) throws(Apple.Darwin.Kernel.File.Clone.Error.Syscall) -> Bool {
            try unsafe source.withUnsafePointer {
                srcCString throws(Apple.Darwin.Kernel.File.Clone.Error.Syscall) in
                try unsafe destination.withUnsafePointer {
                    dstCString throws(Apple.Darwin.Kernel.File.Clone.Error.Syscall) in
                    let result = unsafe Apple.Darwin.Kernel.File.Clone.exclusive(
                        source: UnsafeRawPointer(srcCString).assumingMemoryBound(to: CChar.self),
                        destination: UnsafeRawPointer(dstCString).assumingMemoryBound(to: CChar.self)
                    )

                    if result == 0 {
                        return true
                    }

                    let err = errno
                    if err == ENOTSUP {
                        return false
                    }

                    throw Apple.Darwin.Kernel.File.Clone.Error.Syscall.platform(
                        code: .posix(err),
                        operation: .clonefile
                    )
                }
            }
        }
    }

#endif
