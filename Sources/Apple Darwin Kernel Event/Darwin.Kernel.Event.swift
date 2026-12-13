#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import ISO_9945

    extension Apple_Darwin::Darwin.Kernel {

        public enum Event: Sendable {}
    }

    extension Darwin.Kernel.Event {

        public typealias ID = Tagged<Darwin.Kernel.Event, UInt>
    }

    extension Tagged where Tag == Darwin.Kernel.Event, Underlying == UInt {

        @inlinable
        public static func descriptor(_ value: Int32) -> Self {
            Self(_unchecked: UInt(bitPattern: Int(value)))
        }
    }

#endif
