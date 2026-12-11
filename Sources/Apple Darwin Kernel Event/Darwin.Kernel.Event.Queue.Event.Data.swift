#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import ISO_9945

    extension Darwin.Kernel.Event.Queue.Event {

        public typealias Data = Tagged<Darwin.Kernel.Event.Queue.Event, UInt64>
    }

    extension Darwin.Kernel.Event.Queue.Event.Data {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: kevent's udata is an address the kernel returns unchanged; the value converts to and from a pointer at the C boundary.
        public init(_ pointer: UnsafeMutableRawPointer?) {
            self.init(_unchecked: UInt64(UInt(bitPattern: pointer)))
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: kevent's udata is an address the kernel returns unchanged; the value converts to and from a pointer at the C boundary.
        public init(_ pointer: UnsafeRawPointer) {
            self.init(_unchecked: UInt64(UInt(bitPattern: pointer)))
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: kevent's udata is an address the kernel returns unchanged; the value converts to and from a pointer at the C boundary.
        public init<T>(pointer: UnsafePointer<T>) {
            self.init(_unchecked: UInt64(UInt(bitPattern: pointer)))
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: kevent's udata is an address the kernel returns unchanged; the value converts to and from a pointer at the C boundary.
        public init<T>(pointer: UnsafeMutablePointer<T>) {
            self.init(_unchecked: UInt64(UInt(bitPattern: pointer)))
        }
    }

    extension UnsafeMutableRawPointer {

        @unsafe
        public init?(_ data: Darwin.Kernel.Event.Queue.Event.Data) {
            unsafe self.init(bitPattern: UInt(data.underlying))
        }
    }

    extension Darwin.Kernel.Event.Queue.Event.Data {

        public static let zero: Self = Self(_unchecked: 0)
    }

#endif
