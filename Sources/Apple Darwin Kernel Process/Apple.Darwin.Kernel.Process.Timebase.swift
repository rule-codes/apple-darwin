#if os(macOS)
    internal import Darwin

    extension Apple.Darwin.Kernel.Process {

        public struct Timebase: Sendable, Hashable {
            public var numerator: UInt32

            public var denominator: UInt32

            public init(numerator: UInt32, denominator: UInt32) {
                self.numerator = numerator
                self.denominator = denominator
            }
        }
    }

    extension Apple.Darwin.Kernel.Process.Timebase {

        public static var machine: Self {
            var info = mach_timebase_info_data_t()
            _ = unsafe mach_timebase_info(&info)
            return Self(numerator: info.numer, denominator: info.denom)
        }

        public func duration(ticks: UInt64) -> Swift.Duration {
            .nanoseconds(UInt128(ticks) * UInt128(numerator) / UInt128(max(denominator, 1)))
        }
    }
#endif
