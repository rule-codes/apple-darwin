#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import ISO_9945

    extension Apple.Darwin.Kernel.Event.Queue.Event {

        public typealias Data = Tagged<Apple.Darwin.Kernel.Event.Queue.Event, UInt64>
    }

    extension Apple.Darwin.Kernel.Event.Queue.Event.Data {

        @unsafe
        public init(_ pointer: UnsafeMutableRawPointer?) {
            self.init(_unchecked: UInt64(UInt(bitPattern: pointer)))
        }

        @unsafe
        public init(_ pointer: UnsafeRawPointer) {
            self.init(_unchecked: UInt64(UInt(bitPattern: pointer)))
        }

        @unsafe
        public init<T>(pointer: UnsafePointer<T>) {
            self.init(_unchecked: UInt64(UInt(bitPattern: pointer)))
        }

        @unsafe
        public init<T>(pointer: UnsafeMutablePointer<T>) {
            self.init(_unchecked: UInt64(UInt(bitPattern: pointer)))
        }
    }

    extension UnsafeMutableRawPointer {

        @unsafe
        public init?(_ data: Apple.Darwin.Kernel.Event.Queue.Event.Data) {
            unsafe self.init(bitPattern: UInt(truncatingIfNeeded: data.underlying))
        }
    }

    extension Apple.Darwin.Kernel.Event.Queue.Event.Data {

        public static let zero: Self = Self(_unchecked: 0)
    }

#endif
