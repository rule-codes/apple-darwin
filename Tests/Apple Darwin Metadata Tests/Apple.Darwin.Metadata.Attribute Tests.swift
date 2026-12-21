import Apple_Darwin_Metadata
import Plist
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
    func `the extended attribute is com.apple.metadata followed by the name`() {
        #expect(Apple.Darwin.Metadata.Extended.prefix == "com.apple.metadata:")
        #expect(Apple.Darwin.Metadata.Attribute.kMDItemTitle.extended.name == "com.apple.metadata:kMDItemTitle")
        #expect(Apple.Darwin.Metadata.Attribute.kMDItemAuthors.extended.name == "com.apple.metadata:kMDItemAuthors")
        #expect(Apple.Darwin.Metadata.Attribute.kMDItemRecipients.extended.name == "com.apple.metadata:kMDItemRecipients")
        #expect(Apple.Darwin.Metadata.Attribute.kMDItemDescription.extended.name == "com.apple.metadata:kMDItemDescription")
    }

    @Test
    func `a text is a binary property list of one ASCII string`() {
        let bytes = Plist.Binary.serialize(Swift::String.serialize("Title"))
        #expect(bytes == Fixture.title)
    }

    @Test
    func `a list of texts is a binary property list of an array of strings`() {
        let bytes = Plist.Binary.serialize([Swift::String].serialize(["Ada", "Bo"]))
        #expect(bytes == Fixture.authors)
    }
}

enum Fixture {
    static let title: [UInt8] = [
        0x62, 0x70, 0x6C, 0x69, 0x73, 0x74, 0x30, 0x30,
        0x55, 0x54, 0x69, 0x74, 0x6C, 0x65,
        0x08,
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01, 0x01,
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01,
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x0E,
    ]

    static let authors: [UInt8] = [
        0x62, 0x70, 0x6C, 0x69, 0x73, 0x74, 0x30, 0x30,
        0xA2, 0x01, 0x02,
        0x53, 0x41, 0x64, 0x61,
        0x52, 0x42, 0x6F,
        0x08, 0x0B, 0x0F,
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01, 0x01,
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x03,
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x12,
    ]
}
