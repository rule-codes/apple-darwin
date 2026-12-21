#if canImport(Darwin)

    import Apple_Darwin_Memory
    import Apple_Darwin
    import Cardinal
    import Testing

    enum `Apple.Darwin.Memory.Allocation.Statistics Tests` {}

    extension `Apple.Darwin.Memory.Allocation.Statistics Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
        }
    }

    extension `Apple.Darwin.Memory.Allocation.Statistics Tests`.Test.Unit {
        @Test
        func `capture reports the blocks and bytes in use`() {
            let snapshot = Apple.Darwin.Memory.Allocation.Statistics.capture()
            #expect(snapshot.blocksInUse > 0)
            #expect(snapshot.bytesInUse >= snapshot.blocksInUse)
        }

        @Test
        func `bytes in use grow while an allocation is held`() {
            let before = Apple.Darwin.Memory.Allocation.Statistics.capture()
            let held = [UInt8](repeating: 1, count: 1 << 20)
            let during = Apple.Darwin.Memory.Allocation.Statistics.capture()
            withExtendedLifetime(held) {
                #expect(during.bytesInUse > before.bytesInUse)
            }
        }
    }

#endif
