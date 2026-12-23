#if canImport(Darwin)

    public import Apple_Darwin
    public import Error
    internal import Darwin

    extension Apple.Darwin.Kernel.File.Flags {

        public struct Error: Swift::Error, Sendable, Equatable {
            public let code: Error::Error.Code

            public init(code: Error::Error.Code) {
                self.code = code
            }
        }
    }

    extension Apple.Darwin.Kernel.File.Flags.Error {

        public static let notFound = Self(code: .posix(ENOENT))

        public static let notPermitted = Self(code: .posix(EPERM))

        public static let permissionDenied = Self(code: .posix(EACCES))

        public static let readOnlyFileSystem = Self(code: .posix(EROFS))

        public static let notSupported = Self(code: .posix(ENOTSUP))

        internal static func current() -> Self {
            Self(code: .posix(errno))
        }
    }

#endif
