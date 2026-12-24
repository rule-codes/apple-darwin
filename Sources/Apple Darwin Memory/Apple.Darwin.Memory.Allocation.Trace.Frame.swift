#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    public import Cardinal

    extension Apple.Darwin.Memory.Allocation.Trace {

        public struct Frame: Equatable, Sendable {

            public let module: String

            public let symbol: String?

            public let offset: Cardinal

            public init(module: String, symbol: String?, offset: Cardinal) {
                self.module = module
                self.symbol = symbol
                self.offset = offset
            }
        }
    }

#endif
