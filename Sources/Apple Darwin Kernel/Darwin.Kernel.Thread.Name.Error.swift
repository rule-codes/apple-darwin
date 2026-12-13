#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    public import Error
    internal import Darwin

    extension Apple_Darwin::Darwin.Kernel.Thread.Name {

        public enum Error: Swift::Error, Sendable, Equatable, Hashable {

            case tooLong(length: Int)

            case containsNul

            case platform(code: Error::Error.Code)
        }
    }

    extension Apple_Darwin::Darwin.Kernel.Thread.Name.Error: CustomStringConvertible {
        public var description: Swift::String {
            switch self {
            case .tooLong(let length):
                return "thread name of \(length) bytes is longer than \(Apple_Darwin::Darwin.Kernel.Thread.Name.limit)"

            case .containsNul: return "thread name contains NUL"
            case .platform(let code): return "platform error \(code)"
            }
        }
    }

    extension Apple_Darwin::Darwin.Kernel.Thread.Name.Error {

        internal init(posixErrno: Int32) {
            self = .platform(code: .posix(posixErrno))
        }
    }

#endif
