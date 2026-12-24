#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    internal import Darwin
    internal import Darwin_Kernel_Shims

    extension Apple.Darwin.Kernel.Port {

        public struct Name: Hashable, Sendable, RawRepresentable {

            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Apple.Darwin.Kernel.Port.Name {

        internal func check(_ right: mach_port_right_t) throws(Apple.Darwin.Kernel.Port.Error) {
            guard rawValue != UInt32.max else { throw .deadName }
            var held: mach_port_type_t = 0
            let result = unsafe mach_port_type(swift_mach_task_self(), rawValue, &held)
            guard result == KERN_SUCCESS else { throw Apple.Darwin.Kernel.Port.Error(result) }
            guard held & Self.mask(right) == 0 else { return }
            throw held & Self.mask(MACH_PORT_RIGHT_DEAD_NAME) == 0 ? .invalidRight : .deadName
        }

        internal func count(_ right: mach_port_right_t, by delta: mach_port_delta_t) -> kern_return_t {
            mach_port_mod_refs(swift_mach_task_self(), rawValue, right, delta)
        }

        internal func deallocate() -> kern_return_t {
            mach_port_deallocate(swift_mach_task_self(), rawValue)
        }

        internal func destruct(context: UInt64) -> kern_return_t {
            mach_port_destruct(swift_mach_task_self(), rawValue, 0, mach_port_context_t(context))
        }

        private static func mask(_ right: mach_port_right_t) -> mach_port_type_t {
            1 << (right + 16)
        }
    }

#endif
