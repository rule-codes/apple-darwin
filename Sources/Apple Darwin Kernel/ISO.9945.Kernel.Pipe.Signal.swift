#if canImport(Darwin)

    internal import Darwin
    internal import Error
    @_spi(Syscall) public import ISO_9945
    internal import ISO_9945_Kernel_File

    extension ISO.`9945`.Kernel.Pipe {

        public enum Signal {}
    }

    extension ISO.`9945`.Kernel.Pipe.Signal {

        public static func suppress(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(ISO.`9945`.Kernel.File.Control.Error) {
            guard Darwin.fcntl(descriptor._rawValue, F_SETNOSIGPIPE, 1) >= 0 else {
                throw .platform(Error::Error(code: .posix(errno)))
            }
        }
    }

#endif
