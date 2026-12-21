public import Apple_Darwin
public import Plist

extension Apple.Darwin.Metadata {

    public struct Attribute<Value: Plist.Serializable>: Sendable, Hashable {

        public let name: Swift::String

        public init(name: Swift::String) {
            self.name = name
        }
    }
}

extension Apple.Darwin.Metadata.Attribute {

    public var extended: Apple.Darwin.Metadata.Extended {
        Apple.Darwin.Metadata.Extended(self)
    }
}

extension Apple.Darwin.Metadata.Attribute where Value == Swift::String {

    public static var kMDItemTitle: Self { Self(name: "kMDItemTitle") }

    public static var kMDItemDescription: Self { Self(name: "kMDItemDescription") }
}

extension Apple.Darwin.Metadata.Attribute where Value == [Swift::String] {

    public static var kMDItemAuthors: Self { Self(name: "kMDItemAuthors") }

    public static var kMDItemRecipients: Self { Self(name: "kMDItemRecipients") }
}
