#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import ISO_9945

    extension Apple_Darwin::Darwin.Kernel {

        public enum Event: Sendable {}
    }

    extension Darwin.Kernel.Event {

        public typealias ID = Tagged<Darwin.Kernel.Event, UInt>
    }

    extension Darwin.Kernel.Event {

        /// The identifier of an event on the file descriptor `descriptor`: its bit pattern, as kqueue reads it.
        @inlinable
        public static func id(descriptor: Int32) -> ID {
            ID(_unchecked: UInt(bitPattern: Int(descriptor)))
        }
    }

    extension Tagged where Tag == Darwin.Kernel.Event, Underlying == UInt {

        @available(*, deprecated, message: "rewrite: Darwin.Kernel.Event.id(descriptor: $0)")
        @_disfavoredOverload
        @inlinable
        public init(_ value: Int32) {
            self.init(_unchecked: UInt(bitPattern: Int(value)))
        }
    }

#endif
