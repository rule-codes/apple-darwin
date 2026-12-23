#if os(macOS)
    internal import Darwin

    extension Apple.Darwin.Kernel.Process {

        public struct Descriptors: Sendable, Hashable {
            public let count: Cardinal
        }
    }

    extension Apple.Darwin.Kernel.Process.Descriptors {

        public init(of process: ISO.`9945`.Kernel.Process.ID) throws(Error::Error) {
            let id = Int32(process)
            let stride = MemoryLayout<proc_fdinfo>.stride
            let room = unsafe proc_pidinfo(id, PROC_PIDLISTFDS, 0, nil, 0)
            guard room > 0 else { throw Error::Error(code: .posix(errno)) }
            let entries = UnsafeMutableRawBufferPointer.allocate(
                byteCount: Int(room),
                alignment: MemoryLayout<proc_fdinfo>.alignment
            )
            defer { unsafe entries.deallocate() }
            let used = unsafe proc_pidinfo(id, PROC_PIDLISTFDS, 0, entries.baseAddress, room)
            guard used > 0 else { throw Error::Error(code: .posix(errno)) }
            self.count = Cardinal(UInt(Int(used) / stride))
        }
    }
#endif
