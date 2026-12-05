#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import ISO_9945

    extension Apple_Darwin::Darwin.Kernel {

        public enum Event: Sendable {}
    }

    extension Darwin.Kernel.Event {

        public typealias ID = Tagged<Darwin.Kernel.Event, UInt>
    }

    extension Darwin.Kernel.Event {

        @available(*, deprecated, renamed: "Darwin.Kernel.Event.ID.descriptor(_:)")
        @inlinable
        public static func id(descriptor: Int32) -> ID {
            .descriptor(descriptor)
        }
    }

    extension Tagged where Tag == Darwin.Kernel.Event, Underlying == UInt {

        /// The identifier of an event on the file descriptor `value`: its bit pattern, as kqueue reads it.
        @inlinable
        public static func descriptor(_ value: Int32) -> Self {
            Self(_unchecked: UInt(bitPattern: Int(value)))
        }

        @available(*, deprecated, message: "rewrite: Darwin.Kernel.Event.ID.descriptor($0)")
        @_disfavoredOverload
        @inlinable
        public init(_ value: Int32) {
            self.init(_unchecked: UInt(bitPattern: Int(value)))
        }
    }

#endif
