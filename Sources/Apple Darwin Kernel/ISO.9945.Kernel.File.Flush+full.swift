#if canImport(Darwin)

    public import ISO_9945
    internal import Error
    public import ISO_9945_Kernel_File
    internal import Darwin

    extension ISO.`9945`.Kernel.File.Flush {

        @_spi(Syscall)
        public static func fullFsync(fd: Int32) throws(Error) {
            guard Darwin.fcntl(fd, F_FULLFSYNC) == -1 else { return }
            throw Error.captured()
        }

        @_spi(Syscall)
        public static func barrierFsync(fd: Int32) throws(Error) {
            guard Darwin.fcntl(fd, F_BARRIERFSYNC) == -1 else { return }
            throw Error.captured()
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

    extension ISO.`9945`.Kernel.File.Flush.Error {

        fileprivate static func captured() -> Self {
            let code = Error::Error.Code.captureErrno()
            if let handle = ISO.`9945`.Kernel.Descriptor.Validity.Error(code: code) {
                return .handle(handle)
            }
            return .platform(Error::Error(code: code))
        }
    }

#endif
