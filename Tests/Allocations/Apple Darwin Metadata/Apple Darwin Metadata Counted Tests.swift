#if (os(macOS) || os(Linux)) && !DEBUG
    import Apple_Darwin
    import Apple_Darwin_Metadata
    import Benchmark
    import Testing

    extension Allocations {
        @Test
        func `Extended attribute names`() {
            let attribute = Apple.Darwin.Metadata.Attribute.kMDItemTitle
            Self.record("Apple.Darwin.Metadata.Attribute.Extended.init(_:)", expected: 1) {
                Benchmark.consume(Apple.Darwin.Metadata.Attribute.Extended(attribute))
            }
            Self.record("Apple.Darwin.Metadata.Attribute.extended", expected: 1) {
                Benchmark.consume(attribute.extended)
            }
        }
    }
#endif
