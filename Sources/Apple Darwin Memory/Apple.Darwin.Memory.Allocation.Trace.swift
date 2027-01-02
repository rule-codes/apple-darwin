#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    public import Cardinal
    import Apple_Darwin_Memory_Shims

    extension Apple.Darwin.Memory.Allocation {

        public struct Trace: Equatable, Sendable {

            public let calls: [Call]

            public let lost: Cardinal

            public init(calls: [Call] = [], lost: Cardinal = .zero) {
                self.calls = calls
                self.lost = lost
            }
        }
    }

    extension Apple.Darwin.Memory.Allocation.Trace {

        public static func record<Failure: Swift.Error>(
            depth: Cardinal,
            capacity: Cardinal,
            _ body: () throws(Failure) -> Void
        ) throws(Failure) -> Self? {
            guard
                let trace = unsafe darwin_allocation_trace_start(
                    Int(clamping: depth),
                    Int(clamping: capacity)
                )
            else { return nil }
            defer { unsafe darwin_allocation_trace_free(trace) }
            do throws(Failure) {
                try body()
            } catch {
                unsafe darwin_allocation_trace_stop(trace)
                throw error
            }
            unsafe darwin_allocation_trace_stop(trace)
            return unrecorded { unsafe Self(reading: trace) }
        }

        public static func unrecorded<Value>(_ body: () -> Value) -> Value {
            let paused = darwin_allocation_trace_pause(1)
            defer { _ = darwin_allocation_trace_pause(paused) }
            return body()
        }

        private init(reading trace: OpaquePointer) {
            var calls: [Call] = []
            let count = unsafe darwin_allocation_trace_count(trace)
            calls.reserveCapacity(count)
            for index in 0..<count {
                var length = 0
                var size = 0
                let frames = unsafe darwin_allocation_trace_call(trace, index, &length, &size)
                calls.append(
                    Call(
                        addresses: unsafe Array(UnsafeBufferPointer(start: frames, count: length)),
                        bytes: Cardinal(UInt(size))
                    )
                )
            }
            self.init(calls: calls, lost: Cardinal(UInt(unsafe darwin_allocation_trace_lost(trace))))
        }
    }

#endif
