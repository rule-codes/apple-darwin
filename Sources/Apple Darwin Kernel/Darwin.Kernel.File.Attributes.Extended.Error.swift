#if canImport(Darwin)

    public import Apple_Darwin
    public import Error
    internal import Darwin

    extension Apple_Darwin::Darwin.Kernel.File.Attributes.Extended {

        public struct Error: Swift::Error, Sendable {
            public let code: Error::Error.Code

            public init(code: Error::Error.Code) {
                self.code = code
            }
        }
    }

    extension Apple_Darwin::Darwin.Kernel.File.Attributes.Extended.Error {

        public static let notFound = Error(code: .posix(ENOATTR))

        public static let noSpace = Error(code: .posix(ENOSPC))

        public static let permissionDenied = Error(code: .posix(EACCES))

        @usableFromInline
        internal static func current() -> Self {
            Self(code: .posix(errno))
        }
    }

#endif
