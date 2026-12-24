#if canImport(Darwin)

    @_spi(Syscall) public import ISO_9945
    @_spi(Syscall) internal import ISO_9945_Kernel_File
    internal import Darwin

    extension ISO.`9945`.Kernel.File.Flush {

        @_spi(Syscall)
        public static func fullFsync(fd: Int32) throws(Error) {
            guard Darwin.fcntl(fd, F_FULLFSYNC) == -1 else { return }
            throw Error.current()
        }

        @_spi(Syscall)
        public static func barrierFsync(fd: Int32) throws(Error) {
            guard Darwin.fcntl(fd, F_BARRIERFSYNC) == -1 else { return }
            throw Error.current()
        }

        public static func fullFsync(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Error) {
            try fullFsync(fd: descriptor._rawValue)
        }

        public static func barrierFsync(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Error) {
            try barrierFsync(fd: descriptor._rawValue)
        }
    }

#endif
