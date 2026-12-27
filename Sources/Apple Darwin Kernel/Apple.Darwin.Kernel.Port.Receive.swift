#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    public import Apple_Darwin
    internal import Darwin
    internal import Darwin_Kernel_Shims

    extension Apple.Darwin.Kernel.Port {

        public struct Receive: ~Copyable, Sendable {

            internal let name: Name

            public private(set) var context: UInt64?

            public init() throws(Error) {
                var name: mach_port_name_t = 0
                let result = unsafe mach_port_allocate(swift_mach_task_self(), MACH_PORT_RIGHT_RECEIVE, &name)
                guard result == KERN_SUCCESS else { throw Error(result) }
                self.name = Name(rawValue: name)
                self.context = nil
            }

            public init(context: UInt64) throws(Error) {
                var name: mach_port_name_t = 0
                let result = unsafe swift_mach_port_construct_guarded(context, &name)
                guard result == KERN_SUCCESS else { throw Error(result) }
                self.name = Name(rawValue: name)
                self.context = context
            }

            public init(adopting name: Name, context: UInt64? = nil) throws(Error) {
                try name.check(MACH_PORT_RIGHT_RECEIVE)
                guard try name.isGuarded() == (context != nil) else {
                    throw .kernel(code: KERN_INVALID_ARGUMENT)
                }
                self.name = name
                self.context = context
            }

            public init(unchecked name: Name, context: UInt64? = nil) {
                self.name = name
                self.context = context
            }

            deinit {
                let result =
                    if let context {
                        name.destruct(context: context)
                    } else {
                        name.count(MACH_PORT_RIGHT_RECEIVE, by: -1)
                    }
                precondition(result == KERN_SUCCESS, "the receive right was given back by another owner")
            }
        }
    }

    extension Apple.Darwin.Kernel.Port.Receive {

        public func withName<Result: ~Copyable, Failure: Swift::Error>(
            _ body: (Apple.Darwin.Kernel.Port.Name) throws(Failure) -> Result
        ) throws(Failure) -> Result {
            try body(name)
        }

        public static func borrow<Result: ~Copyable, Failure: Swift::Error>(
            _ name: Apple.Darwin.Kernel.Port.Name,
            context: UInt64? = nil,
            _ body: (borrowing Apple.Darwin.Kernel.Port.Receive) throws(Failure) -> Result
        ) throws(Failure) -> Result {
            let right = Apple.Darwin.Kernel.Port.Receive(unchecked: name, context: context)
            do throws(Failure) {
                let result = try body(right)
                _ = right.take()
                return result
            } catch {
                _ = right.take()
                throw error
            }
        }

        public mutating func addGuard(context: UInt64) throws(Apple.Darwin.Kernel.Port.Error) {
            let result = name.protect(context: context)
            guard result == KERN_SUCCESS else { throw Apple.Darwin.Kernel.Port.Error(result) }
            self.context = context
        }

        public mutating func removeGuard() throws(Apple.Darwin.Kernel.Port.Error) {
            guard let context else { throw .kernel(code: KERN_INVALID_ARGUMENT) }
            let result = name.unprotect(context: context)
            guard result == KERN_SUCCESS else { throw Apple.Darwin.Kernel.Port.Error(result) }
            self.context = nil
        }

        public func makeSendCount() throws(Apple.Darwin.Kernel.Port.Error) -> UInt32 {
            try name.status().mps_mscount
        }

        public func setMakeSendCount(_ count: UInt32) throws(Apple.Darwin.Kernel.Port.Error) {
            let result = name.setSendCount(count)
            guard result == KERN_SUCCESS else { throw Apple.Darwin.Kernel.Port.Error(result) }
        }

        public consuming func take() -> Apple.Darwin.Kernel.Port.Name {
            let name = self.name
            discard self
            return name
        }
    }

#endif
