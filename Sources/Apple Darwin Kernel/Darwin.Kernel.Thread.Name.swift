#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    internal import Darwin

    extension Apple_Darwin::Darwin.Kernel.Thread {

        public struct Name: Hashable, Sendable, CustomStringConvertible {

            public let rawValue: Swift::String

            public init(_ rawValue: Swift::String) throws(Error) {
                if rawValue.utf8.contains(0) {
                    throw .containsNul
                }
                let length = rawValue.utf8.count
                guard length <= Self.limit else {
                    throw .tooLong(length: length)
                }
                self.rawValue = rawValue
            }
        }
    }

    extension Apple_Darwin::Darwin.Kernel.Thread.Name {

        public static let limit = Int(MAXTHREADNAMESIZE) - 1

        public var description: Swift::String { rawValue }

        internal func withCString<Result>(_ body: (UnsafePointer<CChar>) -> Result) -> Result {
            // swift-linter:disable:next chained rawvalue access
            // REASON: Thread.Name is the wrapper; this accessor is where its String storage meets the C call.
            self.rawValue.withCString(body)
        }
    }

#endif
