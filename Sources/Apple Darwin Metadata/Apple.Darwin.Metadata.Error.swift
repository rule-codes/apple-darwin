#if canImport(Darwin)

    public import Apple_Darwin
    public import Apple_Darwin_Kernel
    public import Plist

    extension Apple.Darwin.Metadata {

        public enum Error: Swift::Error, Sendable {

            case extended(Apple.Darwin.Kernel.File.Attributes.Extended.Error)

            case plist(Plist.Error)
        }
    }

#endif
