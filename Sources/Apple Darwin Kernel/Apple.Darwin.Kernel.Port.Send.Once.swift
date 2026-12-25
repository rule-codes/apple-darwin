#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    internal import Darwin
    internal import Darwin_Kernel_Shims

    extension Apple.Darwin.Kernel.Port.Send {

        public struct Once: ~Copyable, Sendable {

            internal let name: Apple.Darwin.Kernel.Port.Name

            public init(to receive: borrowing Apple.Darwin.Kernel.Port.Receive) throws(Apple.Darwin.Kernel.Port.Error) {
                var name: mach_port_t = 0
                var held: mach_msg_type_name_t = 0
                let result = unsafe mach_port_extract_right(
                    swift_mach_task_self(),
                    receive.name.rawValue,
                    mach_msg_type_name_t(MACH_MSG_TYPE_MAKE_SEND_ONCE),
                    &name,
                    &held
                )
                guard result == KERN_SUCCESS else { throw Apple.Darwin.Kernel.Port.Error(result) }
                self.name = Apple.Darwin.Kernel.Port.Name(rawValue: name)
            }

            public init(adopting name: Apple.Darwin.Kernel.Port.Name) throws(Apple.Darwin.Kernel.Port.Error) {
                try name.check(MACH_PORT_RIGHT_SEND_ONCE)
                self.name = name
            }

            public init(unchecked name: Apple.Darwin.Kernel.Port.Name) {
                self.name = name
            }

            deinit {
                let result = name.deallocate()
                precondition(result == KERN_SUCCESS, "the send-once right was given back by another owner")
            }
        }
    }

    extension Apple.Darwin.Kernel.Port.Send.Once {

        public func withName<Result: ~Copyable, Failure: Swift::Error>(
            _ body: (Apple.Darwin.Kernel.Port.Name) throws(Failure) -> Result
        ) throws(Failure) -> Result {
            try body(name)
        }

        public consuming func take() -> Apple.Darwin.Kernel.Port.Name {
            let name = self.name
            discard self
            return name
        }
    }

#endif
