#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    internal import Darwin
    internal import Darwin_Kernel_Shims

    extension Apple.Darwin.Kernel.Port {

        public struct Send: ~Copyable, Sendable {

            internal let name: Name

            public init(to receive: borrowing Receive) throws(Error) {
                let name = receive.name
                let result = mach_port_insert_right(
                    swift_mach_task_self(),
                    name.rawValue,
                    name.rawValue,
                    mach_msg_type_name_t(MACH_MSG_TYPE_MAKE_SEND)
                )
                guard result == KERN_SUCCESS else { throw Error(result) }
                self.name = name
            }

            public init(adopting name: Name) throws(Error) {
                try name.check(MACH_PORT_RIGHT_SEND)
                self.name = name
            }

            public init(unchecked name: Name) {
                self.name = name
            }

            deinit {
                let result = name.deallocate()
                precondition(result == KERN_SUCCESS, "the send right was given back by another owner")
            }
        }
    }

    extension Apple.Darwin.Kernel.Port.Send {

        public func copy() throws(Apple.Darwin.Kernel.Port.Error) -> Apple.Darwin.Kernel.Port.Send {
            guard !name.isDead else { throw .deadName }
            let result = name.count(MACH_PORT_RIGHT_SEND, by: 1)
            guard result == KERN_SUCCESS else {
                try name.check(MACH_PORT_RIGHT_SEND)
                throw Apple.Darwin.Kernel.Port.Error(result)
            }
            return Apple.Darwin.Kernel.Port.Send(unchecked: name)
        }

        public func withName<Result: ~Copyable, Failure: Swift::Error>(
            _ body: (Apple.Darwin.Kernel.Port.Name) throws(Failure) -> Result
        ) throws(Failure) -> Result {
            try body(name)
        }

        public static func borrow<Result: ~Copyable, Failure: Swift::Error>(
            _ name: Apple.Darwin.Kernel.Port.Name,
            _ body: (borrowing Apple.Darwin.Kernel.Port.Send) throws(Failure) -> Result
        ) throws(Failure) -> Result {
            let right = Apple.Darwin.Kernel.Port.Send(unchecked: name)
            do throws(Failure) {
                let result = try body(right)
                _ = right.take()
                return result
            } catch {
                _ = right.take()
                throw error
            }
        }

        public consuming func take() -> Apple.Darwin.Kernel.Port.Name {
            let name = self.name
            discard self
            return name
        }
    }

#endif
