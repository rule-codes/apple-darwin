#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    internal import Darwin

    extension Apple.Darwin.Kernel.Port {

        public enum Error: Swift::Error, Sendable, Equatable, Hashable {

            case invalidName

            case deadName

            case invalidRight

            case noSpace

            case resourceShortage

            case overflow

            case kernel(code: Int32)
        }
    }

    extension Apple.Darwin.Kernel.Port.Error: CustomStringConvertible {
        public var description: Swift::String {
            switch self {
            case .invalidName: return "the name denotes no port right"
            case .deadName: return "the port of the right is gone"
            case .invalidRight: return "the name denotes another kind of port right"
            case .noSpace: return "no room for another port name"
            case .resourceShortage: return "the kernel is out of memory"
            case .overflow: return "too many references to the port right"
            case .kernel(let code): return "kernel error \(code)"
            }
        }
    }

    extension Apple.Darwin.Kernel.Port.Error {

        internal init(_ result: kern_return_t) {
            switch result {
            case KERN_INVALID_NAME:
                self = .invalidName

            case KERN_INVALID_RIGHT:
                self = .invalidRight

            case KERN_NO_SPACE:
                self = .noSpace

            case KERN_RESOURCE_SHORTAGE:
                self = .resourceShortage

            case KERN_UREFS_OVERFLOW:
                self = .overflow

            default:
                self = .kernel(code: result)
            }
        }
    }

#endif
