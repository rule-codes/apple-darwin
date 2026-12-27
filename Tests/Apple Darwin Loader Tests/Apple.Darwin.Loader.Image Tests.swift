#if Loader && os(macOS)
    import Apple_Darwin_Loader
    import Darwin
    import MachO
    import Ordinal
    import Tagged
    import Testing

    @Suite struct `Apple.Darwin.Loader.Image Tests` {

        private typealias Image = Apple.Darwin.Loader.Image

        @Test
        func `the first image is the running program, outside the shared cache`() throws {
            let header = try #require(Image.header(at: .zero))
            let expected = unsafe _dyld_get_image_header(0).map { unsafe UnsafeRawPointer($0) }
            let raw = unsafe header.rawValue
            #expect(unsafe raw == expected)
            #expect(!header.isInSharedCache)
            #expect(Image.slide(at: .zero) != nil)
        }

        @Test
        func `the path of an image reads the same as text and as bytes`() throws {
            let expected = try #require(unsafe _dyld_get_image_name(0).map { unsafe Swift::String(cString: $0) })
            let bytes = Image.withPathBytes(at: .zero) { span in
                span.indices.map { UInt8(bitPattern: span[$0]) }
            }
            #expect(Image.pathString(at: .zero) == expected)
            #expect(bytes == Array(expected.utf8))
        }

        @Test(arguments: [UInt(UInt32.max), UInt(UInt32.max) + 1, UInt.max])
        func `an index that no image has gives nothing`(number: UInt) {
            let index = Image.Index(_unchecked: Ordinal(number))
            #expect(Image.header(at: index) == nil)
            #expect(Image.slide(at: index) == nil)
            #expect(Image.pathString(at: index) == nil)
            #expect(Image.withPathBytes(at: index) { $0.count } == nil)
        }
    }
#endif
