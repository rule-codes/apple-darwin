import ISO_9945

#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    internal import Darwin

    extension Apple.Darwin.Kernel.Event.Queue.Filter {

        public struct Flags: Sendable, Equatable, Hashable, BitwiseCopyable {
            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Apple.Darwin.Kernel.Event.Queue.Filter.Flags {

        public static let trigger = Self(rawValue: UInt32(NOTE_TRIGGER))

        public static let none = Self(rawValue: 0)

        public static func | (lhs: Self, rhs: Self) -> Self {
            Self(rawValue: lhs.rawValue | rhs.rawValue)
        }

        public func contains(_ other: Self) -> Bool {
            (rawValue & other.rawValue) == other.rawValue
        }
    }

    extension Apple.Darwin.Kernel.Event.Queue.Filter.Flags {

        public static let delete = Self(rawValue: UInt32(NOTE_DELETE))

        public static let write = Self(rawValue: UInt32(NOTE_WRITE))

        public static let extend = Self(rawValue: UInt32(NOTE_EXTEND))

        public static let attrib = Self(rawValue: UInt32(NOTE_ATTRIB))

        public static let link = Self(rawValue: UInt32(NOTE_LINK))

        public static let rename = Self(rawValue: UInt32(NOTE_RENAME))

        public static let revoke = Self(rawValue: UInt32(NOTE_REVOKE))
    }

    extension Apple.Darwin.Kernel.Event.Queue.Filter.Flags {

        public static let exit = Self(rawValue: UInt32(NOTE_EXIT))
    }

    extension Apple.Darwin.Kernel.Event.Queue.Filter.Flags {

        public static let seconds = Self(rawValue: UInt32(NOTE_SECONDS))

        public static let microseconds = Self(rawValue: UInt32(NOTE_USECONDS))

        public static let nanoseconds = Self(rawValue: UInt32(NOTE_NSECONDS))

        public static let machTime = Self(rawValue: UInt32(NOTE_MACHTIME))
    }

    extension Apple.Darwin.Kernel.Event.Queue.Filter.Flags {

        public static let absolute = Self(rawValue: UInt32(NOTE_ABSOLUTE))

        public static let continuous = Self(rawValue: UInt32(NOTE_MACH_CONTINUOUS_TIME))
    }

    extension Apple.Darwin.Kernel.Event.Queue.Filter.Flags {

        public static let critical = Self(rawValue: UInt32(NOTE_CRITICAL))

        public static let background = Self(rawValue: UInt32(NOTE_BACKGROUND))

        public static let leeway = Self(rawValue: UInt32(NOTE_LEEWAY))
    }

    extension Apple.Darwin.Kernel.Event.Queue.Filter.Flags {

        internal var cValue: UInt32 { rawValue }
    }

#endif
