#if canImport(Darwin)

    public import CPU

    extension CPU.NUMA {

        public static var state: State { .unavailable }
    }

#endif
