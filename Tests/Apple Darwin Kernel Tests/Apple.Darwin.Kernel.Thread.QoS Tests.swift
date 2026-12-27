#if canImport(Darwin)
    import Apple_Darwin_Kernel
    import Testing

    @Suite struct `Apple.Darwin.Kernel.Thread.QoS Tests` {

        private typealias QoS = Apple.Darwin.Kernel.Thread.QoS

        @Test
        func `each class comes back from its priority, and no other number is a class`() {
            for quality in [QoS.userInteractive, .userInitiated, .default, .utility, .background] {
                #expect(QoS(priority: quality.priority) == quality)
            }
            #expect(QoS(priority: QoS.unspecified.priority) == nil)
            #expect(QoS(priority: .max) == nil)
        }

        @Test
        func `the work of an override runs once, with a class and without one`() {
            for quality in [QoS.utility, .unspecified] {
                var runs = 0
                quality.withOverride { runs += 1 }
                #expect(runs == 1)
            }
        }
    }
#endif
