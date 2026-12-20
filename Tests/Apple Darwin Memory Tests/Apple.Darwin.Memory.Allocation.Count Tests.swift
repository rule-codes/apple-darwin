#if canImport(Darwin)

    import Apple_Darwin_Memory
    import Apple_Darwin
    import Cardinal
    import Darwin
    import Testing

    enum `Apple.Darwin.Memory.Allocation.Count Tests` {}

    extension `Apple.Darwin.Memory.Allocation.Count Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
        }
    }

    @inline(never)
    private func keep<T>(_ value: T) -> T { value }

    extension `Apple.Darwin.Memory.Allocation.Count Tests`.Test.Unit {
        @Test
        func `an empty body makes no allocation call`() {
            _ = Apple.Darwin.Memory.Allocation.Count.capture()
            let count = Apple.Darwin.Memory.Allocation.Count.measure {}
            #expect(count.calls == 0)
        }

        @Test
        func `an array kept past its body is one allocation call`() {
            _ = Apple.Darwin.Memory.Allocation.Count.capture()
            var kept: [Int] = []
            let count = Apple.Darwin.Memory.Allocation.Count.measure {
                kept = keep([Int](repeating: 7, count: 64))
            }
            #expect(count.calls == 1)
            #expect(kept.count == 64)
        }

        @Test
        func `a block freed inside the body is counted`() {
            _ = Apple.Darwin.Memory.Allocation.Count.capture()
            let count = Apple.Darwin.Memory.Allocation.Count.measure {
                unsafe free(malloc(16))
                unsafe free(calloc(4, 8))
                unsafe free(realloc(malloc(8), 4096))
            }
            #expect(count.calls == 4)
        }
    }

#endif
