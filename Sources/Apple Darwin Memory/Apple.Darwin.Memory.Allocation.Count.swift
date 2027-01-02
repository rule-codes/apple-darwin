#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    public import Cardinal
    import Apple_Darwin_Memory_Shims

    extension Apple.Darwin.Memory.Allocation {

        @frozen public struct Count: Sendable, Equatable {

            public let calls: Cardinal

            public let bytes: Cardinal

            public init(calls: Cardinal = .zero, bytes: Cardinal = .zero) {
                self.calls = calls
                self.bytes = bytes
            }
        }
    }

    extension Apple.Darwin.Memory.Allocation.Count {

        public static func capture() -> Self {
            Self(darwin_allocation_count_process())
        }

        public static func measure<Failure: Swift.Error>(
            _ body: () throws(Failure) -> Void
        ) throws(Failure) -> Self {
            let before = Self(darwin_allocation_count_thread())
            try body()
            let after = Self(darwin_allocation_count_thread())
            return Self(
                calls: after.calls.subtract.saturating(before.calls),
                bytes: after.bytes.subtract.saturating(before.bytes)
            )
        }

        private init(_ count: darwin_allocation_count) {
            self.init(calls: Cardinal(UInt(count.calls)), bytes: Cardinal(UInt(count.bytes)))
        }
    }

#endif
