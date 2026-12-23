#if canImport(Darwin)

    public import Apple_Darwin

    extension Apple.Darwin.Kernel.File {

        @frozen public enum Resolution: Sendable, Hashable {

            case follow

            case link
        }
    }

#endif
