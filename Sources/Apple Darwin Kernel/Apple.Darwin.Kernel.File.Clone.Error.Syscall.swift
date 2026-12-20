#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Error

    extension Apple.Darwin.Kernel.File.Clone.Error {

        public enum Syscall: Swift::Error, Sendable {

            case platform(code: Error::Error.Code, operation: Operation)

            case notSupported(operation: Operation)
        }
    }

#endif
