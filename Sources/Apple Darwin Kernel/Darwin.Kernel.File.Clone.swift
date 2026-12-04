#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    internal import Darwin

    extension Darwin.Kernel.File {

        public enum Clone {}
    }

    extension Darwin.Kernel.File.Clone {

        /// Clones `source` (following symlinks) to a new `destination`; returns
        /// `clonefile`'s result and sets `errno`, failing with `EEXIST` for any
        /// existing destination entry, a dangling symlink included.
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
