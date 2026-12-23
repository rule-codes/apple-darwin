#if canImport(Darwin)

    public import Apple_Darwin

    extension Apple.Darwin.Kernel.File.Attributes.Extended {

        public typealias Resolution = Apple.Darwin.Kernel.File.Resolution
    }

#endif
