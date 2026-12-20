#if canImport(Darwin)

    public import Apple_Darwin

    extension Apple.Darwin.Kernel.File.Attributes.Extended {

        @frozen public enum Resolution: Sendable, Hashable {

            case follow

            case link
        }
    }

#endif
