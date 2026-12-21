public import Apple_Darwin

extension Apple.Darwin.Metadata {

    public struct Extended: Sendable, Hashable {

        public let name: Swift::String

        public init<Value>(_ attribute: Apple.Darwin.Metadata.Attribute<Value>) {
            self.name = Self.prefix + attribute.name
        }
    }
}

extension Apple.Darwin.Metadata.Extended {

    public static let prefix: Swift::String = "com.apple.metadata:"
}
