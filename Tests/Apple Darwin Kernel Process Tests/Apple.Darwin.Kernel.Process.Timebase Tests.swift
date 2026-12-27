#if os(macOS)
    import Apple_Darwin_Kernel_Process
    import Testing

    @Suite
    struct `Apple.Darwin.Kernel.Process.Timebase Tests` {
        typealias Timebase = Apple.Darwin.Kernel.Process.Timebase

        @Test
        func `ticks are scaled to nanoseconds`() {
            let timebase = Timebase(numerator: 125, denominator: 3)
            #expect(timebase.duration(ticks: 24) == .nanoseconds(1_000))
        }

        @Test
        func `a count of ticks that overflows the product is still converted`() {
            let timebase = Timebase(numerator: 125, denominator: 125)
            #expect(timebase.duration(ticks: .max) == .nanoseconds(UInt64.max))
        }
    }
#endif
