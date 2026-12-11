#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    public import Cardinal
    import Darwin_Memory_Shims

    extension Apple_Darwin::Darwin.Memory.Allocation {

        public struct Count: Sendable, Equatable {

            public let calls: Cardinal

            public init(calls: Cardinal = .zero) {
                self.calls = calls
            }
        }
    }

    extension Apple_Darwin::Darwin.Memory.Allocation.Count {

        public static func capture() -> Self {
            darwin_allocation_count_start()
            return Self(calls: Cardinal(UInt(bitPattern: darwin_allocation_count_read())))
        }

        public static func measure<Failure: Swift.Error>(
            _ body: () throws(Failure) -> Void
        ) throws(Failure) -> Self {
            let before = capture()
            try body()
            let after = capture()
            return Self(calls: after.calls.subtract.saturating(before.calls))
        }
    }

#endif
