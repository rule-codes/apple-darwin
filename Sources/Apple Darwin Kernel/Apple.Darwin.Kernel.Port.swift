#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin

    extension Apple.Darwin.Kernel {

        public enum Port: Sendable {}
    }

#endif
