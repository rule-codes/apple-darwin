#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import ISO_9945_Kernel_File
    import ISO_9945
    public import String
    internal import Error
    internal import Darwin

    extension Apple.Darwin.Kernel.File.Clone {

        public enum Copyfile {}
    }

    extension Apple.Darwin.Kernel.File.Clone.Copyfile {

        public static func clone(
            source: borrowing Path.Borrowed,
            destination: borrowing Path.Borrowed
        ) throws(Apple.Darwin.Kernel.File.Clone.Error.Syscall) {
            try unsafe source.withUnsafePointer {
                srcCString throws(Apple.Darwin.Kernel.File.Clone.Error.Syscall) in
                try unsafe destination.withUnsafePointer {
                    dstCString throws(Apple.Darwin.Kernel.File.Clone.Error.Syscall) in
                    let srcPtr = unsafe UnsafeRawPointer(srcCString).assumingMemoryBound(
                        to: CChar.self
                    )
                    let dstPtr = unsafe UnsafeRawPointer(dstCString).assumingMemoryBound(
                        to: CChar.self
                    )

                    let result = unsafe copyfile(
                        srcPtr,
                        dstPtr,
                        nil,
                        copyfile_flags_t(COPYFILE_CLONE | COPYFILE_ALL | COPYFILE_EXCL)
                    )

                    guard result == 0 else {
                        throw Apple.Darwin.Kernel.File.Clone.Error.Syscall.platform(
                            code: .posix(errno),
                            operation: .copyfile
                        )
                    }
                }
            }
        }

        public static func data(
            source: borrowing Path.Borrowed,
            destination: borrowing Path.Borrowed
        ) throws(Apple.Darwin.Kernel.File.Clone.Error.Syscall) {
            try unsafe source.withUnsafePointer {
                srcCString throws(Apple.Darwin.Kernel.File.Clone.Error.Syscall) in
                try unsafe destination.withUnsafePointer {
                    dstCString throws(Apple.Darwin.Kernel.File.Clone.Error.Syscall) in
                    let srcPtr = unsafe UnsafeRawPointer(srcCString).assumingMemoryBound(
                        to: CChar.self
                    )
                    let dstPtr = unsafe UnsafeRawPointer(dstCString).assumingMemoryBound(
                        to: CChar.self
                    )

                    let result = unsafe copyfile(
                        srcPtr,
                        dstPtr,
                        nil,
                        copyfile_flags_t(COPYFILE_DATA | COPYFILE_EXCL)
                    )

                    guard result == 0 else {
                        throw Apple.Darwin.Kernel.File.Clone.Error.Syscall.platform(
                            code: .posix(errno),
                            operation: .copyfile
                        )
                    }
                }
            }
        }
    }

#endif
