#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    extension Apple_Darwin::Darwin.Kernel {

        public enum Process: Sendable {}
    }

#endif
