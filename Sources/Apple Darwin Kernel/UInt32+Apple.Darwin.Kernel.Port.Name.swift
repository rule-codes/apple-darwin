#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin

    extension UInt32 {

        public init(_ name: Apple.Darwin.Kernel.Port.Name) {
            self = name.rawValue
        }
    }

#endif
