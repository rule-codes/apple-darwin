#if canImport(Darwin)
    import Clock
    import Apple_Darwin_Kernel
    import Darwin
    import Standard_Library_Extensions_Test_Support
    import Testing

    extension Clock.Suspending {
        @Suite struct Test {
            @Suite struct Unit {}
        }
    }

    extension Clock.Suspending.Test.Unit {
        @Test(.hang)
        func `now lies between two direct readings of CLOCK_UPTIME_RAW`() {
            let before = Self.reading()
            let now = Clock.Suspending.now
            let after = Self.reading()
            #expect(now.offset >= before)
            #expect(now.offset <= after)
        }

        static func reading() -> Duration {
            .nanoseconds(clock_gettime_nsec_np(CLOCK_UPTIME_RAW))
        }
    }
#endif
