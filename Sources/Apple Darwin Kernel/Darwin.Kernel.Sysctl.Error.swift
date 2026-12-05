#if canImport(Darwin)

    public import Apple_Darwin
    public import Error
    internal import Darwin

    extension Apple_Darwin::Darwin.Kernel.Sysctl {

        public struct Error: Swift::Error, Sendable {
            public let code: Error::Error.Code

            public init(code: Error::Error.Code) {
                self.code = code
            }
        }
    }

    extension Apple_Darwin::Darwin.Kernel.Sysctl.Error {

        @usableFromInline
        internal static func current() -> Self {
            Self(code: .posix(errno))
        }
    }

#endif
