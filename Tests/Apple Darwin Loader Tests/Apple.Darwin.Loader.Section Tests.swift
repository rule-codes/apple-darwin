#if Loader && os(macOS)
    import Apple_Darwin_Loader
    import Loader
    import Ordinal
    import Tagged
    import Testing

    @Suite struct `Apple.Darwin.Loader.Section Tests` {

        private typealias Section = Apple.Darwin.Loader.Section

        @Test
        func `the test records of this bundle are found, and no section is empty`() {
            let sections = unsafe Array(Section.all(.swift.tests)).map { $0.span.byteCount }
            #expect(!sections.isEmpty)
            #expect(sections.allSatisfy { $0 > 0 })
        }

        @Test
        func `the bytes and the bounds of a section are the same memory`() throws {
            let bounds = try unsafe #require(Array(Section.all(.swift.tests)).first)
            let address = try unsafe #require(bounds.imageAddress)
            let header = unsafe Apple.Darwin.Loader.Image.Header(rawValue: address)
            let expected = unsafe bounds.buffer
            let read = unsafe Section.withDataBytes(for: .swift.tests, in: header) { buffer in
                unsafe buffer.baseAddress == expected.baseAddress && buffer.count == expected.count
            }
            #expect(read == true)
        }

        @Test
        func `a section that an image lacks gives nothing`() throws {
            let header = try #require(Apple.Darwin.Loader.Image.header(at: .zero))
            #expect(Section.data(for: .swift.fallbackTests, in: header) == nil)
        }
    }
#endif
