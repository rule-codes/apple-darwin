#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    internal import Darwin

    extension Apple.Darwin.Kernel.File {

        public enum Clone {}
    }

    extension Apple.Darwin.Kernel.File.Clone {

        @unsafe
        internal static func exclusive(
            source: UnsafePointer<CChar>,
            destination: UnsafePointer<CChar>
        ) -> Int32 {
            let descriptor = unsafe open(source, O_RDONLY | O_CLOEXEC)
            guard descriptor >= 0 else { return -1 }
            defer {
                let saved = errno
                close(descriptor)
                errno = saved
            }
            return unsafe fclonefileat(descriptor, AT_FDCWD, destination, UInt32(CLONE_NOFOLLOW))
        }
    }

#endif
