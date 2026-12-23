#if canImport(Darwin)

    public import Clock
    internal import Darwin

    extension Clock.Continuous {

        public static var now: Instant {
            Instant(offset: .nanoseconds(clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW)))
        }
    }

#endif
