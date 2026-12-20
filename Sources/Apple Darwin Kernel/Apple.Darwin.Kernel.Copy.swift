#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    extension Apple.Darwin.Kernel {

        public enum Copy: Sendable {}
    }

#endif
