#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import ISO_9945_Kernel_File
    import ISO_9945
    public import String
    internal import Error

    extension Apple.Darwin.Kernel.File.Clone {

        public enum Capability: Sendable, Equatable {

            case reflink

            case none
        }
    }

    extension Apple.Darwin.Kernel.File.Clone.Capability {

        public static func probe(
            at path: borrowing Path.Borrowed
        ) throws(Apple.Darwin.Kernel.File.Clone.Error.Syscall) -> Apple.Darwin.Kernel.File.Clone.Capability {
            let mount: Apple.Darwin.Mount
            do throws(Error::Error) {
                mount = try Apple.Darwin.Mount(containing: path)
            } catch {
                throw .platform(code: error.code, operation: .statfs)
            }
            return mount.kind == "apfs" ? .reflink : .none
        }
    }

#endif
