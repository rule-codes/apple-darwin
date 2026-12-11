public import Apple_Darwin

extension Apple_Darwin::Darwin.Metadata.Attribute {

    public struct Extended: Sendable, Hashable {

        public let name: Swift::String

        public init(_ attribute: Apple_Darwin::Darwin.Metadata.Attribute) {
            self.name = Self.prefix + attribute.name
        }
    }
}

extension Apple_Darwin::Darwin.Metadata.Attribute.Extended {

    public static let prefix: Swift::String = "com.apple.metadata:"
}
