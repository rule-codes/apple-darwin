extension Apple.Darwin.Mount {

    public struct Options: OptionSet, Sendable, Hashable {
        public let rawValue: UInt32

        public init(rawValue: UInt32) {
            self.rawValue = rawValue
        }
    }
}

extension Apple.Darwin.Mount.Options {

    public static let readOnly = Self(rawValue: 0x1)

    public static let synchronous = Self(rawValue: 0x2)

    public static let noExecution = Self(rawValue: 0x4)

    public static let noSetUserID = Self(rawValue: 0x8)

    public static let noDevices = Self(rawValue: 0x10)

    public static let union = Self(rawValue: 0x20)

    public static let asynchronous = Self(rawValue: 0x40)

    public static let contentProtection = Self(rawValue: 0x80)

    public static let exported = Self(rawValue: 0x100)

    public static let removable = Self(rawValue: 0x200)

    public static let quarantine = Self(rawValue: 0x400)

    public static let local = Self(rawValue: 0x1000)

    public static let quota = Self(rawValue: 0x2000)

    public static let root = Self(rawValue: 0x4000)

    public static let hidden = Self(rawValue: 0x10_0000)

    public static let ignoresOwnership = Self(rawValue: 0x20_0000)

    public static let automounted = Self(rawValue: 0x40_0000)

    public static let journaled = Self(rawValue: 0x80_0000)

    public static let noExtendedAttributes = Self(rawValue: 0x100_0000)

    public static let noAccessTime = Self(rawValue: 0x1000_0000)

    public static let snapshot = Self(rawValue: 0x4000_0000)
}
