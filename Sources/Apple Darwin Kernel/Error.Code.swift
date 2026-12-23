#if canImport(Darwin)

    public import Error
    internal import Darwin

    extension Error::Error.Code {

        public static let EAUTH = Self.posix(Darwin::EAUTH)
        public static let EBADARCH = Self.posix(Darwin::EBADARCH)
        public static let EBADEXEC = Self.posix(Darwin::EBADEXEC)
        public static let EBADMACHO = Self.posix(Darwin::EBADMACHO)
        public static let EBADRPC = Self.posix(Darwin::EBADRPC)
        public static let EDEVERR = Self.posix(Darwin::EDEVERR)
        public static let EFTYPE = Self.posix(Darwin::EFTYPE)
        public static let EHOSTDOWN = Self.posix(Darwin::EHOSTDOWN)
        public static let ENEEDAUTH = Self.posix(Darwin::ENEEDAUTH)
        public static let ENOATTR = Self.posix(Darwin::ENOATTR)
        public static let ENODATA = Self.posix(Darwin::ENODATA)
        public static let ENOPOLICY = Self.posix(Darwin::ENOPOLICY)
        public static let ENOSR = Self.posix(Darwin::ENOSR)
        public static let ENOSTR = Self.posix(Darwin::ENOSTR)
        public static let ENOTBLK = Self.posix(Darwin::ENOTBLK)
        public static let ENOTCAPABLE = Self.posix(Darwin::ENOTCAPABLE)
        public static let EPFNOSUPPORT = Self.posix(Darwin::EPFNOSUPPORT)
        public static let EPROCLIM = Self.posix(Darwin::EPROCLIM)
        public static let EPROCUNAVAIL = Self.posix(Darwin::EPROCUNAVAIL)
        public static let EPROGMISMATCH = Self.posix(Darwin::EPROGMISMATCH)
        public static let EPROGUNAVAIL = Self.posix(Darwin::EPROGUNAVAIL)
        public static let EPWROFF = Self.posix(Darwin::EPWROFF)
        public static let EQFULL = Self.posix(Darwin::EQFULL)
        public static let EREMOTE = Self.posix(Darwin::EREMOTE)
        public static let ERPCMISMATCH = Self.posix(Darwin::ERPCMISMATCH)
        public static let ESHLIBVERS = Self.posix(Darwin::ESHLIBVERS)
        public static let ESHUTDOWN = Self.posix(Darwin::ESHUTDOWN)
        public static let ETIME = Self.posix(Darwin::ETIME)
        public static let ETOOMANYREFS = Self.posix(Darwin::ETOOMANYREFS)
        public static let EUSERS = Self.posix(Darwin::EUSERS)
    }

#endif
