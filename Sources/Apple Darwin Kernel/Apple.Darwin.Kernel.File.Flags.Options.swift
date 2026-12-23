#if canImport(Darwin)

    public import Apple_Darwin
    internal import Darwin

    extension Apple.Darwin.Kernel.File.Flags {

        @frozen public struct Options: OptionSet, Sendable, Hashable {
            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Apple.Darwin.Kernel.File.Flags.Options {

        public static let noDump = Self(rawValue: UInt32(UF_NODUMP))

        public static let userImmutable = Self(rawValue: UInt32(UF_IMMUTABLE))

        public static let userAppendOnly = Self(rawValue: UInt32(UF_APPEND))

        public static let opaque = Self(rawValue: UInt32(UF_OPAQUE))

        public static let compressed = Self(rawValue: UInt32(UF_COMPRESSED))

        public static let tracked = Self(rawValue: UInt32(UF_TRACKED))

        public static let dataVault = Self(rawValue: UInt32(UF_DATAVAULT))

        public static let hidden = Self(rawValue: UInt32(UF_HIDDEN))

        public static let archived = Self(rawValue: UInt32(SF_ARCHIVED))

        public static let systemImmutable = Self(rawValue: UInt32(SF_IMMUTABLE))

        public static let systemAppendOnly = Self(rawValue: UInt32(SF_APPEND))

        public static let restricted = Self(rawValue: UInt32(SF_RESTRICTED))

        public static let noUnlink = Self(rawValue: UInt32(SF_NOUNLINK))

        public static let firmLink = Self(rawValue: UInt32(SF_FIRMLINK))

        public static let dataless = Self(rawValue: UInt32(SF_DATALESS))
    }

    extension UInt32 {

        internal init(_ options: Apple.Darwin.Kernel.File.Flags.Options) {
            self = options.rawValue
        }
    }

#endif
