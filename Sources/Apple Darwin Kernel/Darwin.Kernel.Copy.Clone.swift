#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import ISO_9945_Kernel_File
    import ISO_9945
    internal import Darwin

    extension Darwin.Kernel.Copy {

        public enum Clone {}
    }

    extension Darwin.Kernel.Copy.Clone {

        public static func file(
            from sourcePath: borrowing Path.Borrowed,
            to destPath: borrowing Path.Borrowed
        ) throws(Darwin.Kernel.Copy.Error) {
            try unsafe sourcePath.withUnsafePointer { srcCString throws(Darwin.Kernel.Copy.Error) in
                try unsafe destPath.withUnsafePointer {
                    dstCString throws(Darwin.Kernel.Copy.Error) in
                    let result = unsafe Darwin.Kernel.File.Clone.exclusive(
                        source: UnsafeRawPointer(srcCString).assumingMemoryBound(to: CChar.self),
                        destination: UnsafeRawPointer(dstCString).assumingMemoryBound(to: CChar.self)
                    )
                    guard result == 0 else {
                        throw Darwin.Kernel.Copy.Error(posixErrno: errno)
                    }
                }
            }
        }
    }

#endif
