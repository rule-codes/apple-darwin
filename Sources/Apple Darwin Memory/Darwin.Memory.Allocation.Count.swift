#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    public import Cardinal
    import Darwin_Memory_Shims

    extension Apple_Darwin::Darwin.Memory.Allocation {

        @frozen public struct Count: Sendable, Equatable {

            public let calls: Cardinal

            public let bytes: Cardinal

            public init(calls: Cardinal = .zero, bytes: Cardinal = .zero) {
                self.calls = calls
                self.bytes = bytes
            }
        }
    }

    extension Apple_Darwin::Darwin.Memory.Allocation.Count {

        public static func capture() -> Self {
            let process = darwin_allocation_count_read()
            return Self(calls: Cardinal(UInt(process.calls)), bytes: Cardinal(UInt(process.bytes)))
        }

        public static func measure<Failure: Swift.Error>(
            _ body: () throws(Failure) -> Void
        ) throws(Failure) -> Self {
            let before = capture()
            try body()
            let after = capture()
            return Self(
                calls: after.calls.subtract.saturating(before.calls),
                bytes: after.bytes.subtract.saturating(before.bytes)
            )
        }
    }

#endif
