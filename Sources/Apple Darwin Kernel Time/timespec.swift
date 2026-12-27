#if canImport(Darwin)
    import Darwin

    extension timespec {

        package init(_ duration: Duration) {
            let bounded = min(max(duration, .seconds(Int32.min)), .seconds(Int32.max))
            let (seconds, attoseconds) = bounded.components
            self.init(tv_sec: Int(seconds), tv_nsec: Int(attoseconds / 1_000_000_000))
        }

        package init?(_ duration: Duration?) {
            guard let duration else { return nil }
            self.init(duration)
        }
    }

#endif
