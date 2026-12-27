#if canImport(Darwin)

    public import Apple_Darwin

    extension Apple.Darwin.Kernel.File {

        public enum Flags: Sendable {}
    }

#endif
