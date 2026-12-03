#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    internal import Darwin

    extension Apple_Darwin::Darwin.Kernel.Thread {

        public struct ID: Hashable, Sendable, RawRepresentable, CustomStringConvertible {

            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Apple_Darwin::Darwin.Kernel.Thread.ID {
        public var description: String { "mach_port(\(rawValue))" }
    }

    extension Apple_Darwin::Darwin.Kernel.Thread.ID {

        public static var current: Self {
            .init(rawValue: UInt32(unsafe pthread_mach_thread_np(unsafe pthread_self())))
        }
    }

#endif
