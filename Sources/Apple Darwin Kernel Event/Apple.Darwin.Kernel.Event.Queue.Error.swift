#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Error
    import ISO_9945

    extension Apple.Darwin.Kernel.Event.Queue {

        public enum Error: Swift::Error, Sendable, Equatable, Hashable {

            case create(Error::Error.Code)

            case kevent(Error::Error.Code)

            case interrupted
        }
    }

    extension Apple.Darwin.Kernel.Event.Queue.Error: CustomStringConvertible {
        public var description: Swift::String {
            switch self {
            case .create(let code):
                return "kqueue creation failed (\(code))"

            case .kevent(let code):
                return "kevent failed (\(code))"

            case .interrupted:
                return "operation interrupted"
            }
        }
    }

#endif
