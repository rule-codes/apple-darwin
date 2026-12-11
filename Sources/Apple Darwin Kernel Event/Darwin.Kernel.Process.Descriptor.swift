#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)

    @_spi(Syscall) public import ISO_9945
    internal import Darwin

    extension Darwin.Kernel.Process {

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
