#if os(macOS)

    extension Apple.Darwin.Kernel.Socket.Virtual {

        public struct Port: RawRepresentable, Sendable, Equatable, Hashable {
            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Apple.Darwin.Kernel.Socket.Virtual.Port {

        public static let any = Self(rawValue: .max)
    }

    extension UInt32 {

        public init(_ port: Apple.Darwin.Kernel.Socket.Virtual.Port) {
            self = port.rawValue
        }
    }

#endif
