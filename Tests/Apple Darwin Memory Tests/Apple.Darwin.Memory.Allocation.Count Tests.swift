#if canImport(Darwin)

    import Apple_Darwin_Memory
    import Apple_Darwin
    import Cardinal
    import Darwin
    import Standard_Library_Extensions_Test_Support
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

        @Test
        func `the bytes of an allocation are counted`() {
            var kept: [UInt8] = []
            let count = Apple.Darwin.Memory.Allocation.Count.measure {
                kept = keep([UInt8](repeating: 7, count: 4096))
            }
            #expect(count.calls == 1)
            #expect(count.bytes >= 4096)
            #expect(kept.count == 4096)
        }

        @Test(.hang)
        func `an allocation on another thread is in capture and not in measure`() {
            let before = Apple.Darwin.Memory.Allocation.Count.capture()
            var thread: pthread_t?
            let created = unsafe pthread_create(
                &thread,
                nil,
                { _ in
                    unsafe free(keep(malloc(1 << 20)))
                    return nil
                },
                nil
            )
            #expect(created == 0)
            let measured = Apple.Darwin.Memory.Allocation.Count.measure {
                if let thread = unsafe thread { _ = unsafe pthread_join(thread, nil) }
            }
            let after = Apple.Darwin.Memory.Allocation.Count.capture()
            #expect(after.bytes.subtract.saturating(before.bytes) >= 1_048_576 as Cardinal)
            #expect(measured.bytes < 1_048_576 as Cardinal)
        }
    }

#endif
