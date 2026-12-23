#if canImport(Darwin)

    public import ISO_9945
    public import ISO_9945_Kernel_Socket
    internal import Darwin

    extension ISO.`9945`.Kernel.Socket.Option.Name {

        public static let noSIGPIPE = Self(rawValue: SO_NOSIGPIPE)

        public static let reusePort = Self(rawValue: SO_REUSEPORT)
    }

#endif
