#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    extension Apple.Darwin.Kernel.Socket {

        public enum Virtual: Sendable {}
    }

#endif
