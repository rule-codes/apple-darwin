#if canImport(Darwin)

    public import ISO_9945
    internal import Darwin

    extension ISO.`9945`.Kernel.File.Seek.Whence {

        public static let hole = Self(rawValue: SEEK_HOLE)

        public static let data = Self(rawValue: SEEK_DATA)
    }

#endif
