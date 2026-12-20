import Apple_Darwin_Metadata
import Testing

enum `Apple.Darwin.Metadata.Attribute Tests` {}

extension `Apple.Darwin.Metadata.Attribute Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
    }
}

extension `Apple.Darwin.Metadata.Attribute Tests`.Test.Unit {
    @Test
    func `the attributes carry Apple's names`() {
        #expect(Apple.Darwin.Metadata.Attribute.kMDItemTitle.name == "kMDItemTitle")
        #expect(Apple.Darwin.Metadata.Attribute.kMDItemAuthors.name == "kMDItemAuthors")
        #expect(Apple.Darwin.Metadata.Attribute.kMDItemRecipients.name == "kMDItemRecipients")
        #expect(Apple.Darwin.Metadata.Attribute.kMDItemDescription.name == "kMDItemDescription")
    }

    @Test
    func `title and description take a string, authors and recipients an array of strings`() {
        #expect(Apple.Darwin.Metadata.Attribute.kMDItemTitle.kind == .string)
        #expect(Apple.Darwin.Metadata.Attribute.kMDItemAuthors.kind == .array(.string))
        #expect(Apple.Darwin.Metadata.Attribute.kMDItemRecipients.kind == .array(.string))
        #expect(Apple.Darwin.Metadata.Attribute.kMDItemDescription.kind == .string)
    }

    @Test
    func `an array of strings is not a string`() {
        #expect(Apple.Darwin.Metadata.Attribute.Kind.array(.string) != .string)
    }

    @Test
    func `the extended attribute is com.apple.metadata followed by the name`() {
        #expect(Apple.Darwin.Metadata.Attribute.Extended.prefix == "com.apple.metadata:")
        #expect(Apple.Darwin.Metadata.Attribute.kMDItemTitle.extended.name == "com.apple.metadata:kMDItemTitle")
        #expect(Apple.Darwin.Metadata.Attribute.kMDItemAuthors.extended.name == "com.apple.metadata:kMDItemAuthors")
        #expect(Apple.Darwin.Metadata.Attribute.kMDItemRecipients.extended.name == "com.apple.metadata:kMDItemRecipients")
        #expect(Apple.Darwin.Metadata.Attribute.kMDItemDescription.extended.name == "com.apple.metadata:kMDItemDescription")
    }
}
