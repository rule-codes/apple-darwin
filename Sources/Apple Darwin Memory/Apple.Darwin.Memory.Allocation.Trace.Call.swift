#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    public import Cardinal

    extension Apple.Darwin.Memory.Allocation.Trace {

        public struct Call: Equatable, Sendable {

            public let addresses: [UInt]

            public let bytes: Cardinal

            public init(addresses: [UInt], bytes: Cardinal) {
                self.addresses = addresses
                self.bytes = bytes
            }
        }
    }

#endif
