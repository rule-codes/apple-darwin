#if canImport(Darwin)

    public import Apple_Darwin

    extension Apple_Darwin::Darwin.Kernel.File.Attributes.Extended {

        @frozen public enum Resolution: Sendable, Hashable {

            case follow

            case link
        }
    }

#endif
