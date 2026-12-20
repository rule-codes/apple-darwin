#if canImport(Darwin)

    public import Memory
    internal import Darwin

    extension Memory.Map.Advice {

        public static var free: Self {
            Self(rawValue: MADV_FREE)
        }

        public static var zeroWiredPages: Self {
            Self(rawValue: MADV_ZERO_WIRED_PAGES)
        }
    }

#endif
