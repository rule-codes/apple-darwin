#if canImport(Darwin)

    import Apple_Darwin
    import Apple_Darwin_Memory
    import Cardinal
    import Darwin
    import Testing

    @inline(never)
    private func keep(_ block: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { unsafe block }

    @inline(never)
    private func tracedNamedAllocation() {
        unsafe free(keep(malloc(40)))
    }

    @inline(never)
    private func tracedShallowAllocation() {
        unsafe free(keep(malloc(56)))
    }

    @inline(never)
    private func tracedUncountedAllocation() {
        unsafe free(keep(malloc(72)))
    }

    private func named(
        _ name: String,
        in trace: Apple.Darwin.Memory.Allocation.Trace
    ) -> [Apple.Darwin.Memory.Allocation.Trace.Call] {
        let frames = Apple.Darwin.Memory.Allocation.Trace.frames(trace.calls.flatMap(\.addresses))
        return trace.calls.filter { call in
            call.addresses.contains { frames[$0]?.symbol?.contains(name) == true }
        }
    }

    @Suite
    struct `Apple.Darwin.Memory.Allocation.Trace Tests` {
        @Test
        func `a function that no module exports is named, with each of its calls and its bytes`() throws {
            let trace = try #require(
                Apple.Darwin.Memory.Allocation.Trace.record(depth: Cardinal(32), capacity: Cardinal(4096)) {
                    for _ in 0..<3 { tracedNamedAllocation() }
                }
            )
            let calls = named("tracedNamedAllocation", in: trace)
            #expect(calls.map(\.bytes) == [Cardinal(40), Cardinal(40), Cardinal(40)])
            let innermost = try #require(calls.first?.addresses.first)
            let frame = Apple.Darwin.Memory.Allocation.Trace.frames([innermost])[innermost]
            #expect(frame?.symbol?.contains("tracedNamedAllocation") == true)
        }

        @Test
        func `the depth bounds the addresses of a call`() throws {
            let trace = try #require(
                Apple.Darwin.Memory.Allocation.Trace.record(depth: .one, capacity: Cardinal(4096)) {
                    tracedShallowAllocation()
                }
            )
            #expect(trace.calls.allSatisfy { $0.addresses.count <= 1 })
            #expect(named("tracedShallowAllocation", in: trace).count == 1)
        }

        @Test
        func `a recording changes no count`() {
            _ = Apple.Darwin.Memory.Allocation.Count.capture()
            let plain = Apple.Darwin.Memory.Allocation.Count.measure { tracedUncountedAllocation() }
            var recorded = Apple.Darwin.Memory.Allocation.Count()
            _ = Apple.Darwin.Memory.Allocation.Trace.record(depth: Cardinal(32), capacity: Cardinal(4096)) {
                recorded = Apple.Darwin.Memory.Allocation.Count.measure { tracedUncountedAllocation() }
            }
            #expect(plain == Apple.Darwin.Memory.Allocation.Count(calls: .one, bytes: Cardinal(72)))
            #expect(plain == recorded)
        }
    }

#endif
