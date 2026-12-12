#if (os(macOS) || os(Linux)) && !DEBUG
    import Apple_Darwin
    import Apple_Darwin_Metadata
    import Benchmark
    import Testing

    extension Allocations {
        @Test
        func `Extended attribute names`() {
            let attribute = Darwin.Metadata.Attribute.kMDItemTitle
            Self.record("Apple_Darwin::Darwin.Metadata.Attribute.Extended.init(_:)", expected: 1) {
                Benchmark.consume(Darwin.Metadata.Attribute.Extended(attribute))
            }
            Self.record("Apple_Darwin::Darwin.Metadata.Attribute.extended", expected: 1) {
                Benchmark.consume(attribute.extended)
            }
        }
    }
#endif
