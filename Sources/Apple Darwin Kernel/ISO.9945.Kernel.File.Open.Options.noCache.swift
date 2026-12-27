#if canImport(Darwin)

    public import ISO_9945
    internal import Darwin

    extension ISO.`9945`.Kernel.File.Open.Options {

        public static let noCache = Self(rawValue: 1 << 30)

        public static let eventOnly = Self(rawValue: O_EVTONLY)
    }

#endif
