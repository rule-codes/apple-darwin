#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import ISO_9945_Kernel_File
    public import ISO_9945
    public import String
    internal import Darwin

    extension Apple.Darwin.Kernel.Copy {

        public enum Clone {}
    }

    extension Apple.Darwin.Kernel.Copy.Clone {

        public static func file(
            from sourcePath: borrowing Path.Borrowed,
            to destPath: borrowing Path.Borrowed
        ) throws(ISO.`9945`.Kernel.Copy.Error) {
            try unsafe sourcePath.withUnsafePointer { srcCString throws(ISO.`9945`.Kernel.Copy.Error) in
                try unsafe destPath.withUnsafePointer {
                    dstCString throws(ISO.`9945`.Kernel.Copy.Error) in
                    let result = unsafe Apple.Darwin.Kernel.File.Clone.exclusive(
                        source: UnsafeRawPointer(srcCString).assumingMemoryBound(to: CChar.self),
                        destination: UnsafeRawPointer(dstCString).assumingMemoryBound(to: CChar.self)
                    )
                    guard result == 0 else {
                        throw ISO.`9945`.Kernel.Copy.Error(posixErrno: errno)
                    }
                }
            }
        }
    }

#endif
