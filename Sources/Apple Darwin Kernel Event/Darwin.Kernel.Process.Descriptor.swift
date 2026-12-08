#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    @_spi(Syscall) public import ISO_9945
    internal import Darwin

    extension Darwin.Kernel.Process {

        /// A descriptor that becomes readable once a process has exited: Darwin's counterpart of
        /// Linux's process descriptor.
        ///
        /// It is a kqueue that holds one process filter for the exit of the process. A kqueue is
        /// itself readable when it holds an event, so the descriptor can be waited on by any
        /// readiness source, another kqueue included. Reading it is not needed; the exit status
        /// is taken by waiting for the process as usual.
        public struct Descriptor: ~Copyable, Sendable {

            @_spi(Syscall)
            public let descriptor: ISO.`9945`.Kernel.Descriptor

            @_spi(Syscall)
            @inlinable
            public init(descriptor: consuming ISO.`9945`.Kernel.Descriptor) {
                self.descriptor = descriptor
            }
        }
    }

    extension Darwin.Kernel.Process.Descriptor {

        /// The descriptor for the exit of the process `pid`.
        ///
        /// A process that has already exited, and is not yet waited for, gives a descriptor that
        /// is readable at once, as on Linux.
        public static func create(
            pid: ISO.`9945`.Kernel.Process.ID
        ) throws(Darwin.Kernel.Event.Queue.Error) -> Darwin.Kernel.Process.Descriptor {
            let descriptor = ISO.`9945`.Kernel.Descriptor(_rawValue: try Darwin.Kernel.Event.Queue.create())
            let raw = descriptor._rawValue
            let exit = Darwin.Kernel.Event.Queue.Event(
                id: Darwin.Kernel.Event.ID(_unchecked: UInt(bitPattern: Int(Int32(pid)))),
                filter: .process,
                flags: .add | .clear,
                fflags: .exit
            )
            do throws(Darwin.Kernel.Event.Queue.Error) {
                try Darwin.Kernel.Event.Queue.register(rawDescriptor: raw, events: [exit])
            } catch .kevent(let code) where code.posix == ESRCH {
                // The process is gone already: make the queue readable with a user event.
                let gone = Darwin.Kernel.Event.Queue.Event(
                    id: Darwin.Kernel.Event.ID(_unchecked: 0),
                    filter: .user,
                    flags: .add | .clear,
                    fflags: .trigger
                )
                try Darwin.Kernel.Event.Queue.register(rawDescriptor: raw, events: [gone])
            }
            return Darwin.Kernel.Process.Descriptor(descriptor: descriptor)
        }
    }

    extension ISO.`9945`.Kernel.Descriptor {

        public init(_ processDescriptor: consuming Darwin.Kernel.Process.Descriptor) {
            self = processDescriptor.descriptor
        }
    }

    extension Darwin.Kernel.Process.Descriptor {

        public consuming func close() {
            _ = consume self
        }
    }

#endif
