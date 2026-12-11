public import Apple_Darwin

extension Apple_Darwin::Darwin.Metadata {

    public struct Attribute: Sendable, Hashable {

        public let name: Swift::String

        public let kind: Kind

        public init(name: Swift::String, kind: Kind) {
            self.name = name
            self.kind = kind
        }
    }
}

extension Apple_Darwin::Darwin.Metadata.Attribute {

    public var extended: Extended {
        Extended(self)
    }
}

extension Apple_Darwin::Darwin.Metadata.Attribute {

    public static let kMDItemTitle = Self(name: "kMDItemTitle", kind: .string)

    public static let kMDItemAuthors = Self(name: "kMDItemAuthors", kind: .array(.string))

    public static let kMDItemRecipients = Self(name: "kMDItemRecipients", kind: .array(.string))

    public static let kMDItemDescription = Self(name: "kMDItemDescription", kind: .string)
}
