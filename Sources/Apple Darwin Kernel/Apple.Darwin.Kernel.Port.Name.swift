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

        internal var isDead: Bool { rawValue == UInt32.max }

        internal func protect(context: UInt64) -> kern_return_t {
            mach_port_guard(swift_mach_task_self(), rawValue, mach_port_context_t(context), 0)
        }

        internal func unprotect(context: UInt64) -> kern_return_t {
            mach_port_unguard(swift_mach_task_self(), rawValue, mach_port_context_t(context))
        }

        internal func status() throws(Apple.Darwin.Kernel.Port.Error) -> mach_port_status_t {
            var status = mach_port_status_t()
            var size = mach_msg_type_number_t(
                MemoryLayout<mach_port_status_t>.size / MemoryLayout<integer_t>.size
            )
            let result = withUnsafeMutableBytes(of: &status) { bytes in
                unsafe mach_port_get_attributes(
                    swift_mach_task_self(),
                    rawValue,
                    MACH_PORT_RECEIVE_STATUS,
                    bytes.baseAddress?.assumingMemoryBound(to: integer_t.self),
                    &size
                )
            }
            guard result == KERN_SUCCESS else { throw Apple.Darwin.Kernel.Port.Error(result) }
            return status
        }

        internal func isGuarded() throws(Apple.Darwin.Kernel.Port.Error) -> Bool {
            try status().mps_flags & UInt32(MACH_PORT_STATUS_FLAG_GUARDED) != 0
        }

        internal func setSendCount(_ count: UInt32) -> kern_return_t {
            mach_port_set_mscount(swift_mach_task_self(), rawValue, count)
        }

        private static func mask(_ right: mach_port_right_t) -> mach_port_type_t {
            1 << (right + 16)
        }
    }

#endif
