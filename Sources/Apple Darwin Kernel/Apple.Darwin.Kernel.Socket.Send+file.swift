#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    @_spi(Syscall) public import ISO_9945
    import Error
    internal import Darwin

    extension Apple.Darwin.Kernel.Socket.Send {

        public static func file(
            _ file: borrowing ISO.`9945`.Kernel.Descriptor,
            offset: inout ISO.`9945`.Kernel.File.Offset,
            count: ISO.`9945`.Kernel.File.Size,
            to socket: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> ISO.`9945`.Kernel.File.Size {
            guard Int(count) > 0 else { return ISO.`9945`.Kernel.File.Size(Int64(0)) }
            var length = off_t(Int(count))
            let start = off_t(offset.underlying)
            let result = unsafe sendfile(file._rawValue, socket._rawValue, start, &length, nil, 0)
            guard result == 0 || (length > 0 && (errno == EAGAIN || errno == EINTR)) else {
                throw ISO.`9945`.Kernel.Socket.Error(code: .posix(errno))
            }
            offset = ISO.`9945`.Kernel.File.Offset(Int64(start + length))
            return ISO.`9945`.Kernel.File.Size(Int64(length))
        }
    }

#endif
