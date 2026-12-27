#if canImport(Darwin)
    import Apple_Darwin_Kernel
    import Testing

    @Suite struct `Apple.Darwin.Identity.UUID Tests` {

        private typealias UUID = Apple.Darwin.Identity.UUID

        private let text = "00112233-4455-6677-8899-aabbccddeeff"

        @Test
        func `a text is read as its bytes and written back in either case`() throws {
            let bytes = try #require(UUID.parse(text))
            #expect(bytes.0 == 0x00)
            #expect(bytes.1 == 0x11)
            #expect(bytes.15 == 0xFF)
            #expect(UUID.unparse(bytes) == text)
            #expect(UUID.unparse(bytes, case: .upper) == "00112233-4455-6677-8899-AABBCCDDEEFF")
        }

        @Test
        func `the bytes of the written text are its 36 characters`() throws {
            let bytes = try #require(UUID.parse(text))
            let written = UUID.withUnparsedBytes(bytes) { span in
                span.indices.map { UInt8(bitPattern: span[$0]) }
            }
            #expect(written == Array(text.utf8))
            #expect(UUID.withUnparsed(bytes) { $0 } == text)
        }

        @Test(arguments: ["", "00112233", "00112233-4455-6677-8899-aabbccddeefg"])
        func `a text that is no UUID gives nothing`(text: String) {
            #expect(UUID.parse(text) == nil)
        }
    }
#endif
