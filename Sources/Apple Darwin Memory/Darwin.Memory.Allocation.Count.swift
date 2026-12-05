#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    public import Cardinal
    import Darwin_Memory_Shims

    extension Apple_Darwin::Darwin.Memory.Allocation {

        /// A running count of the allocation calls one thread made: every `malloc`, `calloc`, `realloc` and aligned
        /// allocation of every zone, counted as the allocator reports it to `malloc_logger`. A block that is
        /// allocated and freed again is counted, which `Statistics` cannot see.
        ///
        /// The count is the calling thread's own, so work on other threads, other tests running in parallel
        /// included, is not in it.
        public struct Count: Sendable, Equatable {

            /// The number of allocation calls.
            public let calls: Cardinal

            public init(calls: Cardinal = .zero) {
                self.calls = calls
            }
        }
    }

    extension Apple_Darwin::Darwin.Memory.Allocation.Count {

        /// The calling thread's count since it first captured one. The first capture on a thread starts its count.
        public static func capture() -> Self {
            darwin_allocation_count_start()
            return Self(calls: Cardinal(UInt(bitPattern: darwin_allocation_count_read())))
        }

        /// The allocation calls `body` made on the calling thread.
        public static func measure<Failure: Swift.Error>(
            _ body: () throws(Failure) -> Void
        ) throws(Failure) -> Self {
            let before = capture()
            try body()
            let after = capture()
            return Self(calls: Cardinal(after.calls.rawValue - before.calls.rawValue))
        }
    }

#endif
